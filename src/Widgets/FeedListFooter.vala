//	This file is part of FeedReader.
//
//	FeedReader is free software: you can redistribute it and/or modify
//	it under the terms of the GNU General Public License as published by
//	the Free Software Foundation, either version 3 of the License, or
//	 (at your option) any later version.
//
//	FeedReader is distributed in the hope that it will be useful,
//	but WITHOUT ANY WARRANTY; without even the implied warranty of
//	MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
//	GNU General Public License for more details.
//
//	You should have received a copy of the GNU General Public License
//	along with FeedReader.  If not, see <http://www.gnu.org/licenses/>.

public class FeedReader.FeedListFooter : Gtk.Box {

	private Gtk.ActionBar m_action_bar;
	private Gtk.Box m_box;
	private Gtk.Stack m_addStack;
	private Gtk.Spinner m_addSpinner;
	private AddButton m_addButton;
	private RemoveButton m_removeButton;

	public FeedListFooter () {
		Object (orientation: Gtk.Orientation.HORIZONTAL, spacing: 0);
		m_action_bar = new Gtk.ActionBar () {
			hexpand = true
		};
		m_action_bar.get_style_context ().add_class ("flat");
		m_addButton = new AddButton ();
		m_removeButton = new RemoveButton ();
		m_addSpinner = new Gtk.Spinner ();
		Utils.set_widget_margin (m_addSpinner, 4);
		m_addSpinner.start ();
		m_addStack = new Gtk.Stack ();
		m_addStack.add_named (m_addButton, "button");
		m_addStack.add_named (m_addSpinner, "spinner");
		m_box = new Gtk.Box (Gtk.Orientation.HORIZONTAL, 0);
		m_box.append (m_addStack);
		m_box.append (m_removeButton);
		m_action_bar.pack_start (m_box);
		this.append (m_action_bar);

		if (!FeedReaderBackend.get_default ().supportFeedManipulation ()) {
			m_addButton.set_sensitive (false);
			m_removeButton.set_sensitive (false);
		}
	}

	public void setBusy () {
		m_addStack.set_visible_child_name ("spinner");
	}

	public void setReady () {
		m_addStack.set_visible_child_name ("button");
		m_addSpinner.start ();
	}

	public void setRemoveButtonSensitive (bool sensitive) {
		if (FeedReaderApp.get_default ().isOnline () && FeedReaderBackend.get_default ().supportFeedManipulation ())
		{
			m_removeButton.set_sensitive (sensitive);
		}
	}

	public void setSelectedRow (FeedListType type, string id) {
		m_removeButton.setSelectedRow (type, id);
	}

	public void setAddButtonSensitive (bool active) {
		if (FeedReaderBackend.get_default ().supportFeedManipulation ())
		{
			m_addButton.set_sensitive (active);
			m_removeButton.set_sensitive (active);
		}
	}

	public void showError (string errmsg) {
		var label = new Gtk.Label (errmsg);
		Utils.set_widget_margin (label, 20);

		var pop = new Gtk.Popover ();
		pop.set_parent (m_addStack);
		pop.set_child (label);
		pop.popup ();
	}
}


public class FeedReader.AddButton : Gtk.Grid {
	public AddButton () {
		var add_feed_button = new Gtk.Button.with_label (_("Add Feed...")) {
			has_frame = false
		};

		var add_folder_button = new Gtk.Button.with_label (_("Add Folder...")) {
			has_frame = false
		};

		var add_grid = new Gtk.Grid () {
		    margin_top = 3,
		    margin_bottom = 3,
		    row_spacing = 3
		};
		add_grid.attach (add_feed_button, 0, 0);
		add_grid.attach (add_folder_button, 0, 1);

		var add_popover = new Gtk.Popover ();
		add_popover.set_child (add_grid);

		var btn_box = new Gtk.Box (Gtk.Orientation.HORIZONTAL, 4);
		btn_box.append (new Gtk.Image.from_icon_name ("list-add-symbolic"));
		btn_box.append (new Gtk.Label (_("Add Feed or Folder...")));

		var add_button = new Gtk.MenuButton () {
			child = btn_box,
			popover = add_popover
		};
		add_button.get_style_context ().add_class ("flat");

		add_feed_button.clicked.connect (() => {
			add_popover.popdown ();
			new AddFeedDialog ();
		});

		add_folder_button.clicked.connect (() => {
			add_popover.popdown ();
			new AddFolderDialog ();
		});

		attach (add_button, 0, 0);
	}
}

public class FeedReader.RemoveButton : Gtk.Button {
	private FeedListType m_type;
	private string m_id;

	public RemoveButton () {
		set_child (new Gtk.Image.from_icon_name ("list-remove-symbolic"));
		clicked.connect (onClick);
		set_tooltip_text (_("Remove feed or category"));
	}

	public void onClick () {
		var pop = new RemovePopover (this, m_type, m_id);
		pop.removeX ();
	}

	public void setSelectedRow (FeedListType type, string id) {
		m_type = type;
		m_id = id;
	}
}
