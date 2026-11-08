import Gio from 'gi://Gio';
import GLib from 'gi://GLib';
import GObject from 'gi://GObject';
import Shell from 'gi://Shell';
import St from 'gi://St';

import {Extension} from 'resource:///org/gnome/shell/extensions/extension.js';
import * as Main from 'resource:///org/gnome/shell/ui/main.js';
import {QuickSettingsItem} from 'resource:///org/gnome/shell/ui/quickSettings.js';

const APP_ID = 'org.gnome.Extensions.desktop';
const ICON_NAMES = ['org.gnome.Extensions-symbolic', 'application-x-addon-symbolic'];
const WAIT_INTERVAL_MS = 100;
const WAIT_ATTEMPTS = 100;

// Built like the Settings button in js/ui/status/system.js, so it picks up
// the same 'icon-button' styling, focus handling and session-mode rules.
const ExtensionsItem = GObject.registerClass(
class ExtensionsItem extends QuickSettingsItem {
    _init() {
        super._init({
            style_class: 'icon-button',
            can_focus: true,
            child: new St.Icon({gicon: new Gio.ThemedIcon({names: ICON_NAMES})}),
        });

        this.connect('clicked', () => {
            Main.overview.hide();
            Main.panel.closeQuickSettings();
            this._app?.activate();
        });

        Shell.AppSystem.get_default().connectObject(
            'installed-changed', () => this._sync(), this);
        Main.sessionMode.connectObject('updated', () => this._sync(), this);
        this._sync();
    }

    _sync() {
        this._app = Shell.AppSystem.get_default().lookup_app(APP_ID);
        this.accessible_name = this._app?.get_name() ?? 'Extensions';
        this.visible = this._app !== null && Main.sessionMode.allowSettings;
    }
});

export default class QuickSettingsExtensionsShortcut extends Extension {
    enable() {
        this._attempts = 0;
        if (this._tryAdd())
            return;

        // Quick Settings builds its indicators asynchronously at startup,
        // so the bottom row may not exist yet when we are enabled.
        this._waitId = GLib.timeout_add(GLib.PRIORITY_DEFAULT, WAIT_INTERVAL_MS, () => {
            if (this._tryAdd() || ++this._attempts >= WAIT_ATTEMPTS) {
                if (!this._item)
                    console.warn(`${this.uuid}: Quick Settings action row not found`);
                this._waitId = 0;
                return GLib.SOURCE_REMOVE;
            }
            return GLib.SOURCE_CONTINUE;
        });
    }

    disable() {
        if (this._waitId) {
            GLib.source_remove(this._waitId);
            this._waitId = 0;
        }
        this._item?.destroy();
        this._item = null;
    }

    _tryAdd() {
        const row = Main.panel.statusArea.quickSettings?._system?._systemItem?.child;
        if (!row)
            return false;

        // The Settings button is the row's only child that holds the Settings app.
        const settingsItem = row.get_children().find(child => '_settingsApp' in child);
        if (!settingsItem)
            return false;

        this._item = new ExtensionsItem();
        row.insert_child_above(this._item, settingsItem);
        return true;
    }
}
