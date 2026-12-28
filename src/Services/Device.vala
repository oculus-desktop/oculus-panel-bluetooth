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

/* A BlueZ device, read from the proxy's cache: BlueZ leaves out what a device has not told it */
public class BluetoothIndicator.Services.Device : DBusProxy {
    public bool connected {
        get {
            return flag ("Connected");
        }
    }

    public bool paired {
        get {
            return flag ("Paired");
        }
    }

    public string? address {
        owned get {
            return text ("Address");
        }
    }

    public string? alias {
        owned get {
            return text ("Alias");
        }
    }

    public string? icon {
        owned get {
            return text ("Icon");
        }
    }

    public string? modalias {
        owned get {
            return text ("Modalias");
        }
    }

    public string? name {
        owned get {
            return text ("Name");
        }
    }

    public async void connect_device () throws Error {
        yield call ("Connect", null, DBusCallFlags.NONE, -1, null);
    }

    public async void disconnect_device () throws Error {
        yield call ("Disconnect", null, DBusCallFlags.NONE, -1, null);
    }

    private bool flag (string property) {
        var value = get_cached_property (property);
        return value != null && value.get_boolean ();
    }

    private string? text (string property) {
        var value = get_cached_property (property);
        return value == null ? null : value.get_string ();
    }
}
