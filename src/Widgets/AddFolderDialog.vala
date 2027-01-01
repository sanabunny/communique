/*
* SPDX-License-Identifier: GPL-3.0-or-later
* SPDX-FileCopyrightText: 2021 Your Name <singharajdeep97@gmail.com>
*/

public class FeedReader.AddFolderDialog : Gtk.Window {
    private Gtk.Entry name_entry;

    public AddFolderDialog () {
        Object (
            resizable: false,
            modal: true,
            transient_for: MainWindow.get_default ()
        );
    }

    construct {
        var name_label = new Gtk.Label (_("Name:"));

        name_entry = new Gtk.Entry ();

        var entry_grid = new Gtk.Grid () {
            row_spacing = 6,
            column_spacing = 6
        };
        entry_grid.attach (name_label, 0, 0);
        entry_grid.attach (name_entry, 1, 0);

        var cancel_button = new Gtk.Button.with_label (_("Cancel"));
        cancel_button.clicked.connect (() => {
            destroy ();
        });

        var add_folder_button = new Gtk.Button.with_label (_("Add Folder"));
        add_folder_button.get_style_context ().add_class ("suggested-action");
        add_folder_button.clicked.connect (() => {
            add_folder ();
        });

        var action_area = new Gtk.Box (Gtk.Orientation.HORIZONTAL, 6) {
            halign = Gtk.Align.END,
            margin_top = 12,
            valign = Gtk.Align.END,
            vexpand = true
        };
        action_area.append (cancel_button);
        action_area.append (add_folder_button);

        var main_grid = new Gtk.Box (Gtk.Orientation.VERTICAL, 0);
        Utils.set_widget_margin (main_grid, 12);
        main_grid.append (entry_grid);
        main_grid.append (action_area);

        set_child (main_grid);

    }

    private void add_folder () {
        string name = name_entry.text;

        if (name == "") {
            name_entry.grab_focus ();
            return;
        }

        Logger.debug ("add_folder");

        FeedReaderBackend.get_default ().addCategory (name, "", true);

        this.destroy ();

        FeedReaderBackend.get_default ().startSync (false);

        // set_busy ();
    }
}
