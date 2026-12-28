/*-
 * Copyright (c) 2015-2023 elementary LLC. (https://elementary.io)
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU Library General Public License as published by
 * the Free Software Foundation, either version 2.1 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU Library General Public License for more details.
 *
 * You should have received a copy of the GNU Library General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>.
 */

public class BluetoothIndicator.Services.ObexManager : Object {
    public signal void transfer_added (string address, BluetoothIndicator.Services.Obex.Transfer transfer);
    public signal void transfer_removed (BluetoothIndicator.Services.Obex.Transfer transfer);
    public signal void transfer_active (string address);
    private GLib.DBusObjectManagerClient object_manager;
    public GLib.HashTable<BluetoothIndicator.Services.Obex.Transfer, string> active_transfers;
    // Transfers whose session is still being looked up
    private GenericSet<Obex.Transfer> pending = new GenericSet<Obex.Transfer> (direct_hash, direct_equal);

    construct {
        active_transfers = new GLib.HashTable <BluetoothIndicator.Services.Obex.Transfer, string> (GLib.direct_hash, GLib.direct_equal);
        create_manager.begin ();
    }

    private async void create_manager () {
        try {
            object_manager = yield new GLib.DBusObjectManagerClient.for_bus.begin (
                BusType.SESSION,
                GLib.DBusObjectManagerClientFlags.NONE,
                "org.bluez.obex",
                "/",
                object_manager_proxy_get_type
            );
            object_manager.get_objects ().foreach ((object) => {
                object.get_interfaces ().foreach ((iface) => on_interface_added (object, iface));
            });
            object_manager.interface_added.connect (on_interface_added);
            object_manager.interface_removed.connect (on_interface_removed);
            object_manager.object_added.connect ((object) => {
                object.get_interfaces ().foreach ((iface) => on_interface_added (object, iface));
            });
            object_manager.object_removed.connect ((object) => {
                object.get_interfaces ().foreach ((iface) => on_interface_removed (object, iface));
            });
        } catch (Error e) {
            critical (e.message);
        }
    }

    private GLib.Type object_manager_proxy_get_type (DBusObjectManagerClient manager, string object_path, string? interface_name) {
        if (interface_name == null)
            return typeof (GLib.DBusObjectProxy);

        switch (interface_name) {
            case "org.bluez.obex.Transfer1":
                return typeof (BluetoothIndicator.Services.Obex.Transfer);
            default:
                return typeof (GLib.DBusProxy);
        }
    }

    private void on_interface_added (GLib.DBusObject object, GLib.DBusInterface iface) {
        if (iface is BluetoothIndicator.Services.Obex.Transfer) {
            add_transfer.begin ((BluetoothIndicator.Services.Obex.Transfer) iface);
        }
    }

    /* A transfer is shown on the device at the other end of its session */
    private async void add_transfer (Obex.Transfer transfer) {
        pending.add (transfer);
        string destination;
        try {
            var reply = yield transfer.get_connection ().call (
                "org.bluez.obex", transfer.session, "org.freedesktop.DBus.Properties", "Get",
                new Variant ("(ss)", "org.bluez.obex.Session1", "Destination"), new VariantType ("(v)"),
                DBusCallFlags.NONE, -1, null
            );
            destination = reply.get_child_value (0).get_variant ().get_string ();
        } catch (Error e) {
            warning ("Couldn't read the session of a transfer: %s", e.message);
            pending.remove (transfer);
            return;
        }

        // Gone while its session was looked up
        if (!pending.remove (transfer)) {
            return;
        }

        active_transfers[transfer] = destination;
        transfer.g_properties_changed.connect ((changed, invalid) => {
            transfer_active (destination);
        });
        transfer_added (destination, transfer);
        // It may have moved in the meantime
        transfer_active (destination);
    }

    private void on_interface_removed (GLib.DBusObject object, GLib.DBusInterface iface) {
         if (iface is BluetoothIndicator.Services.Obex.Transfer) {
            unowned BluetoothIndicator.Services.Obex.Transfer transfer = (BluetoothIndicator.Services.Obex.Transfer) iface;
            pending.remove (transfer);
            if (active_transfers.contains (transfer)) {
                active_transfers.remove (transfer);
            }
            transfer_removed (transfer);
        }
    }
}
