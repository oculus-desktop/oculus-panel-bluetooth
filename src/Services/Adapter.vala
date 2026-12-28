/*-
 * Copyright (c) 2015-2018 elementary LLC. (https://elementary.io)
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

/*
 * A BlueZ adapter, read from the proxy's cache. A generated interface proxy would ask BlueZ, and wait, for each
 * property that is missing, and wait for each write.
 */
public class BluetoothIndicator.Services.Adapter : DBusProxy {
    // While writes are on their way, the last one says how the adapter is going to be
    private uint writing = 0;
    private bool wanted;

    public bool powered {
        get {
            var value = get_cached_property ("Powered");
            return value != null && value.get_boolean ();
        }
    }

    public async void set_powered (bool value) {
        if (value == (writing > 0 ? wanted : powered)) {
            return;
        }

        wanted = value;
        writing++;
        try {
            yield call (
                "org.freedesktop.DBus.Properties.Set",
                new Variant ("(ssv)", "org.bluez.Adapter1", "Powered", new Variant.boolean (value)),
                DBusCallFlags.NONE, -1, null
            );
        } catch (Error e) {
            warning ("Couldn't power the adapter: %s", e.message);
        }

        writing--;
    }
}
