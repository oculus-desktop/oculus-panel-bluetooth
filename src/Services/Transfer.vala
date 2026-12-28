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

/* An obexd transfer, read from the proxy's cache: a name or file is not there for every transfer */
public class BluetoothIndicator.Services.Obex.Transfer : DBusProxy {
    public string? status {
        owned get {
            return text ("Status");
        }
    }

    public string? session {
        owned get {
            return text ("Session");
        }
    }

    public string? name {
        owned get {
            return text ("Name");
        }
    }

    public string? filename {
        owned get {
            return text ("Filename");
        }
    }

    public uint64 size {
        get {
            return number ("Size");
        }
    }

    public uint64 transferred {
        get {
            return number ("Transferred");
        }
    }

    private string? text (string property) {
        var value = get_cached_property (property);
        return value == null ? null : value.get_string ();
    }

    private uint64 number (string property) {
        var value = get_cached_property (property);
        return value == null ? 0 : value.get_uint64 ();
    }
}
