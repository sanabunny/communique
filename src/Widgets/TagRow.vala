/*
* SPDX-License-Identifier: GPL-3.0-or-later
* SPDX-FileCopyrightText: 2021 Your Name <singharajdeep97@gmail.com>
*/

public class FeedReader.TagRow : Gtk.ListBoxRow {

	private Gtk.Box m_box;
	private Gtk.Label m_label;
	private bool m_exits;
	private string m_catID;
	private ColorCircle m_circle;
	private ColorPopover m_pop;
	private Gtk.Revealer m_revealer;
	private Gtk.Box m_eventBox;
	public string m_name;
	public Tag m_tag;
	public signal void moveUP ();
	public signal void removeRow ();

	public TagRow (Tag tag) {
		m_tag = tag;
		m_exits = true;
		m_name = m_tag.getTitle ().replace ("&","&amp;");
		m_catID = CategoryID.TAGS.to_string ();

		var rowhight = 30;
		m_box = new Gtk.Box (Gtk.Orientation.HORIZONTAL, 0);

		m_circle = new ColorCircle (m_tag.getColor ());
		m_circle.margin_start = 24;
		m_pop = new ColorPopover (m_circle);

		m_circle.clicked.connect ((color) => {
		});

		m_pop.newColorSelected.connect ((color) => {
			m_circle.newColor (color);
			m_tag.setColor (color);
			FeedReaderBackend.get_default ().updateTagColor (m_tag);
		});

		m_label = new Gtk.Label (m_name);
		m_label.set_use_markup (true);
		m_label.set_size_request (0, rowhight);
		m_label.set_ellipsize (Pango.EllipsizeMode.END);
		m_label.set_alignment (0, 0.5f);

		m_box.pack_start (m_circle, false, false, 8);
		m_box.pack_start (m_label, true, true, 0);

		m_revealer = new Gtk.Revealer ();
		m_revealer.set_transition_type (Gtk.RevealerTransitionType.SLIDE_DOWN);
		m_revealer.add (m_box);
		m_revealer.set_reveal_child (false);

		m_eventBox = new Gtk.Box (Gtk.Orientation.VERTICAL, 0);
		m_eventBox.append (m_revealer);
		var click_ctrl = new Gtk.GestureClick ();
		click_ctrl.set_button (3);
		click_ctrl.pressed.connect ((n_press, x, y) => {
			if (n_press == 1) {
				onClick (x, y);
			}
		});
		m_eventBox.add_controller (click_ctrl);

		this.add (m_eventBox);

		if (Utils.canManipulateContent ()) {
			var drop_target = new Gtk.DropTarget (typeof (string), Gdk.DragAction.COPY);
			drop_target.enter.connect ((x, y) => {
				this.set_state_flags (Gtk.StateFlags.PRELIGHT, false);
				return Gdk.DragAction.COPY;
			});
			drop_target.leave.connect (() => {
				this.unset_state_flags (Gtk.StateFlags.PRELIGHT);
			});
			drop_target.drop.connect ((val, x, y) => {
				this.unset_state_flags (Gtk.StateFlags.PRELIGHT);
				return onDragDataReceived (val.get_string ());
			});
			this.add_controller (drop_target);
		}
	}

	private bool onDragDataReceived (string? payload) {
		if (payload == null || !payload.has_prefix ("article:")) {
			return false;
		}
		string articleID = payload.substring ("article:".length);
		Article article = DataBase.readOnly ().read_article (articleID);
		Logger.debug (@"drag articleID: $articleID");

		if (m_tag.getTagID () != TagID.NEW) {
			FeedReaderBackend.get_default ().tagArticle (article, m_tag, true);
			return true;
		} else {
			showRenamePopover (article);
			return true;
		}
	}

	private void onClick (double x, double y) {
		if (!Utils.canManipulateContent ()) {
			return;
		}

		var actions = new GLib.SimpleActionGroup ();

		var rename_tag_action = new GLib.SimpleAction ("rename", null);
		rename_tag_action.activate.connect (() => {
			showRenamePopover ();
		});
		actions.add_action (rename_tag_action);

		var delete_tag_action = new GLib.SimpleAction ("remove", null);
		delete_tag_action.activate.connect (() => {
			if (this.is_selected ()) {
				moveUP ();
			}

			uint time = 300;
			this.reveal (false, time);

			string text = _("Tag \"%s\" removed").printf (m_name);
			var notification = MainWindow.get_default ().showNotification (text);
			ulong eventID = notification.dismissed.connect ( () => {
				Logger.debug ("TagRow: delete Tag");
				FeedReaderBackend.get_default ().deleteTag (m_tag);
			});
			notification.action.connect ( () => {
				notification.disconnect (eventID);
				this.reveal (true, time);
				notification.dismiss ();
			});
		});
		actions.add_action (delete_tag_action);

		this.insert_action_group ("row", actions);

		var menu = new GLib.Menu ();
		menu.append (_("Rename Tag"), "row.rename");
		menu.append (_("Remove Tag"), "row.remove");

		var popover = new Gtk.PopoverMenu.from_model (menu);
		popover.set_parent (this);
		popover.has_arrow = false;
		popover.set_pointing_to ({ (int) x, (int) y, 1, 1 });
		popover.closed.connect (() => {
			popover.unparent ();
		});
		popover.popup ();
	}

	public void update (string name) {
		m_label.set_text (name.replace ("&","&amp;"));
		m_label.set_use_markup (true);
	}

	public Tag getTag () {
		return m_tag;
	}

	public void setExits (bool subscribed) {
		m_exits = subscribed;
	}

	public bool stillExits () {
		return m_exits;
	}

	public bool isRevealed () {
		return m_revealer.get_reveal_child ();
	}

	public void reveal (bool reveal, uint duration = 500) {
		m_revealer.set_transition_duration (duration);
		m_revealer.set_reveal_child (reveal);
	}

	private void showRenamePopover (Article? article = null) {
		var popRename = new Gtk.Popover ();
		popRename.set_parent (this);
		popRename.set_position (Gtk.PositionType.BOTTOM);
		popRename.closed.connect ( () => {
			this.unset_state_flags (Gtk.StateFlags.PRELIGHT);
			popRename.unparent ();
		});

		var renameEntry = new Gtk.Entry ();
		renameEntry.set_text (m_name);
		renameEntry.activate.connect ( () => {
			if (m_tag.getTagID () != TagID.NEW) {
				popRename.popdown ();
				m_tag = FeedReaderBackend.get_default ().renameTag (m_tag, renameEntry.get_text ());
			} else if (article != null) {
				m_tag = FeedReaderBackend.get_default ().createTag (renameEntry.get_text ());
				popRename.popdown ();
				FeedReaderBackend.get_default ().tagArticle (article, m_tag, true);
			}
		});

		string label = _ ("rename");
		if (m_tag.getTagID () == TagID.NEW && article != null) {
			label = _ ("add");
		}

		var renameButton = new Gtk.Button.with_label (label);
		renameButton.get_style_context ().add_class ("suggested-action");
		renameButton.clicked.connect ( () => {
			renameEntry.activate ();
		});

		var renameBox = new Gtk.Box (Gtk.Orientation.HORIZONTAL, 5);
		renameBox.margin = 5;
		renameBox.pack_start (renameEntry, true, true, 0);
		renameBox.pack_start (renameButton, false, false, 0);

		popRename.set_child (renameBox);
		this.set_state_flags (Gtk.StateFlags.PRELIGHT, false);
		popRename.popup ();
	}
}
