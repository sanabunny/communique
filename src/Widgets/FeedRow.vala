/*
* SPDX-License-Identifier: GPL-3.0-or-later
* SPDX-FileCopyrightText: 2021 Your Name <singharajdeep97@gmail.com>
*/

public class FeedReader.FeedRow : Gtk.ListBoxRow {

	private Feed m_feed;
	private string m_parentCatID;
	private Gtk.Box m_box;
	private Gtk.Label m_label;
	private bool m_subscribed;
	private Gtk.Revealer m_revealer;
	private Gtk.Image m_icon;
	private Gtk.Label m_unread;
	private Gtk.Box m_eventBox;
	private Gtk.Box m_unreadBox;
	private bool m_unreadActive = false;
	private bool m_unreadHovered;
	private Gtk.Stack m_unreadStack;
	private uint m_timeout_source_id;
	public signal void setAsRead (FeedListType type, string id);
	public signal void copyFeedURL (string id);
	public signal void moveUP ();
	public signal void deselectRow ();
	public signal void row_drag_begin ();
	public signal void row_drag_end ();

	public FeedRow (Feed feed, string parentCat, int level) {
		m_subscribed = true;
		m_parentCatID = parentCat;
		m_feed = feed;

		if (m_feed.getFeedID () != FeedID.SEPARATOR.to_string ()) {
			var rowhight = 30;
			m_box = new Gtk.Box (Gtk.Orientation.HORIZONTAL, 0) {
				hexpand = true,
				margin_top = 2,
				margin_bottom = 2
			};
			m_icon = createFavIcon ();
			m_icon.margin_start = level * 24 + 8;
			m_icon.margin_end = 8;
			m_icon.pixel_size = 16;

			m_label = new Gtk.Label (null) {
				halign = Gtk.Align.START,
				hexpand = true
			};
			m_label.set_markup (m_feed.getTitle ());
			// m_label.set_size_request (0, rowhight);
			m_label.set_ellipsize (Pango.EllipsizeMode.END);
			// m_label.set_alignment (0, 0.5f);

			m_unread = new Gtk.Label (null);
			// m_unread.set_size_request (0, 24);
			// m_unread.set_alignment (0.8f, 0.5f);
			m_unread.get_style_context ().add_class (Granite.STYLE_CLASS_BADGE);

			m_unreadStack = new Gtk.Stack ();
			m_unreadStack.set_transition_type (Gtk.StackTransitionType.NONE);
			m_unreadStack.set_transition_duration (0);
			m_unreadStack.add_named (m_unread, "unreadCount");
			m_unreadStack.add_named (new Gtk.Label (""), "nothing");
			var markIcon = new Gtk.Image.from_icon_name ("mail-read-symbolic");
			markIcon.tooltip_markup = Granite.markup_accel_tooltip ({"<Shift>a"}, "Mark as Read");
			m_unreadStack.add_named (markIcon, "mark");

			m_unreadBox = new Gtk.Box (Gtk.Orientation.HORIZONTAL, 0) {
				margin_start = 8,
				margin_end = 8,
				halign = Gtk.Align.END
			};
			m_unreadBox.append (m_unreadStack);
			var unread_click = new Gtk.GestureClick ();
			unread_click.set_button (1);
			unread_click.pressed.connect ((n_press, x, y) => {
				if (n_press == 1) {
					onUnreadClick ();
				}
			});
			m_unreadBox.add_controller (unread_click);
			var unread_motion = new Gtk.EventControllerMotion ();
			unread_motion.enter.connect ((x, y) => {
				onUnreadEnter ();
			});
			unread_motion.leave.connect (() => {
				onUnreadLeave ();
			});
			m_unreadBox.add_controller (unread_motion);
			activateUnreadEventbox (true);

			m_box.append (m_icon);
			m_box.append (m_label);
			m_box.append (m_unreadBox);

			m_eventBox = new Gtk.Box (Gtk.Orientation.HORIZONTAL, 0);
			if (m_feed.getFeedID () != FeedID.ALL.to_string ()) {
				var click_ctrl = new Gtk.GestureClick ();
				click_ctrl.set_button (3);
				click_ctrl.pressed.connect ((n_press, x, y) => {
					if (n_press == 1) {
						onClick (x, y);
					}
				});
				m_eventBox.add_controller (click_ctrl);
			}
			m_eventBox.append (m_box);

			m_revealer = new Gtk.Revealer ();
			m_revealer.set_transition_type (Gtk.RevealerTransitionType.SLIDE_DOWN);
			m_revealer.set_child (m_eventBox);
			m_revealer.set_reveal_child (false);
			this.set_child (m_revealer);

			set_unread_count (m_feed.getUnread ());

			if (m_feed.getFeedID () != FeedID.ALL.to_string ()
				&& !Settings.general ().get_boolean ("only-feeds")
				&& Utils.canManipulateContent ()
			&& FeedReaderBackend.get_default ().supportCategories ()) {
				var drag_source = new Gtk.DragSource ();
				drag_source.set_actions (Gdk.DragAction.MOVE);
				drag_source.prepare.connect ((x, y) => {
					Logger.debug ("FeedRow: drag prepare");
					var val = GLib.Value (typeof (string));
					val.set_string ("feed:" + m_feed.getFeedID () + "," + m_parentCatID);
					return new Gdk.ContentProvider.for_value (val);
				});
				drag_source.drag_begin.connect ((drag) => {
					row_drag_begin ();
				});
				drag_source.drag_end.connect ((drag, delete_data) => {
					row_drag_end ();
				});
				drag_source.drag_cancel.connect ((drag, reason) => {
					row_drag_end ();
					return false;
				});
				this.add_controller (drag_source);
			}
		}
	}

	~FeedRow () {
		activateUnreadEventbox (false);
	}

	public Gtk.Image createFavIcon () {
		var icon = new Gtk.Image.from_icon_name ("internet-feed");

		var favicon = FavIcon.for_feed (m_feed);
		favicon.get_surface.begin ( (obj, res) => {
			var texture = favicon.get_surface.end (res);
			if (texture != null) {
				icon.set_from_paintable (texture);
				m_icon.get_style_context ().remove_class ("fr-sidebar-symbolic");
			}
		});
		ulong handler_id = favicon.surface_changed.connect ((feed, texture) => {
			icon.set_from_paintable (texture);
			icon.get_style_context ().remove_class ("fr-sidebar-symbolic");
		});
		icon.destroy.connect (() => {
			favicon.disconnect (handler_id);
		});

		return icon;
	}

	private void onClick (double x, double y) {
		if (!Utils.canManipulateContent ()) {
			return;
		}

		var actions = new GLib.SimpleActionGroup ();

		var mark_as_read_action = new GLib.SimpleAction ("mark-as-read", null);
		mark_as_read_action.activate.connect (() => {
			setAsRead (FeedListType.FEED, m_feed.getFeedID ());
		});
		actions.add_action (mark_as_read_action);

		var copy_url_action = new GLib.SimpleAction ("copy-url", null);
		copy_url_action.activate.connect (() => {
			copyFeedURL (m_feed.getFeedID ());
		});
		actions.add_action (copy_url_action);

		var rename_action = new GLib.SimpleAction ("rename", null);
		rename_action.activate.connect (() => {
			showRenamePopover ();
		});
		actions.add_action (rename_action);

		var remove_action = new GLib.SimpleAction ("remove", null);
		remove_action.activate.connect (() => {
			RemoveThisFeed ();
		});
		actions.add_action (remove_action);

		this.insert_action_group ("row", actions);

		var menu = new GLib.Menu ();
		if (m_feed.getUnread () != 0) {
			var read_section = new GLib.Menu ();
			read_section.append (_("Mark as read"), "row.mark-as-read");
			menu.append_section (null, read_section);
		}
		var url_section = new GLib.Menu ();
		url_section.append (_("Copy URL"), "row.copy-url");
		menu.append_section (null, url_section);

		var manage_section = new GLib.Menu ();
		manage_section.append (_("Rename"), "row.rename");
		manage_section.append (_("Remove"), "row.remove");
		menu.append_section (null, manage_section);

		var popover = new Gtk.PopoverMenu.from_model (menu);
		popover.set_parent (this);
		popover.has_arrow = false;
		popover.set_pointing_to ({ (int) x, (int) y, 1, 1 });
		popover.closed.connect (() => {
			popover.unparent ();
		});
		popover.popup ();
	}

	private void showRenamePopover () {
		var popRename = new Gtk.Popover ();
		popRename.set_parent (this);
		popRename.set_position (Gtk.PositionType.BOTTOM);
		popRename.closed.connect (() => {
			this.unset_state_flags (Gtk.StateFlags.PRELIGHT);
			popRename.unparent ();
		});

		var renameEntry = new Gtk.Entry ();
		renameEntry.set_text (m_feed.getTitle ());
		renameEntry.activate.connect (() => {
			popRename.popdown ();
			FeedReaderBackend.get_default ().renameFeed (m_feed.getFeedID (), renameEntry.get_text ());
		});

		var renameButton = new Gtk.Button.with_label (_ ("Rename"));
		renameButton.get_style_context ().add_class ("suggested-action");
		renameButton.clicked.connect (() => {
			renameEntry.activate ();
		});

		var renameBox = new Gtk.Box (Gtk.Orientation.HORIZONTAL, 5);
		Utils.set_widget_margin (renameBox, 5);
		renameBox.append (renameEntry);
		renameBox.append (renameButton);

		popRename.set_child (renameBox);
		this.set_state_flags (Gtk.StateFlags.PRELIGHT, false);
		popRename.popup ();
	}

	public void set_unread_count (uint unread_count) {
		m_feed.setUnread (unread_count);

		if (m_feed.getUnread () > 0 && !m_unreadHovered) {
			m_unreadStack.set_visible_child_name ("unreadCount");
			m_unread.set_text (m_feed.getUnread ().to_string ());
		} else if (!m_unreadHovered) {
			m_unreadStack.set_visible_child_name ("nothing");
		} else {
			m_unreadStack.set_visible_child_name ("mark");
		}
	}

	private void onUnreadClick () {
		if (!m_unreadActive) {
			return;
		}
		if (m_unreadHovered && m_feed.getUnread () > 0) {
			setAsRead (FeedListType.FEED, m_feed.getFeedID ());
		}
	}

	private void onUnreadEnter () {
		if (!m_unreadActive) {
			return;
		}
		m_unreadHovered = true;
		if (m_feed.getUnread () > 0) {
			m_unreadStack.set_visible_child_name ("mark");
		}
	}

	private void onUnreadLeave () {
		if (!m_unreadActive) {
			return;
		}
		m_unreadHovered = false;
		if (m_feed.getUnread () > 0) {
			m_unreadStack.set_visible_child_name ("unreadCount");
		} else {
			m_unreadStack.set_visible_child_name ("nothing");
		}
	}

	public void upUnread () {
		set_unread_count (m_feed.getUnread () + 1);
	}

	public void downUnread () {
		if (m_feed.getUnread () > 0) {
			set_unread_count (m_feed.getUnread () - 1);
		}
	}

	public void update (string text, uint unread_count) {
		m_label.set_text (text.replace ("&","&amp;"));
		set_unread_count (unread_count);
	}

	public void setSubscribed (bool subscribed) {
		m_subscribed = subscribed;
	}

	public string getCatID () {
		return m_parentCatID;
	}

	public string getID () {
		return m_feed.getFeedID ();
	}

	public string getName () {
		return m_feed.getTitle ();
	}

	public bool isSubscribed () {
		return m_subscribed;
	}

	public uint getUnreadCount () {
		return m_feed.getUnread ();
	}

	public bool isRevealed () {
		return m_revealer.get_reveal_child ();
	}

	public void reveal (bool reveal, uint duration = 500) {
		if (m_timeout_source_id > 0) {
			GLib.Source.remove (m_timeout_source_id);
			m_timeout_source_id = 0;
		}

		if (reveal) {
			this.show ();
		}

		m_revealer.set_transition_duration (duration);
		m_revealer.set_reveal_child (reveal);
		if (!reveal) {
			if (this.is_selected ()) {
				deselectRow ();
			}

			m_timeout_source_id = GLib.Timeout.add (duration, () => {
				this.hide ();
				m_timeout_source_id = 0;
				return false;
			});
		}
	}

	public void activateUnreadEventbox (bool activate) {
		m_unreadActive = activate;
	}

	private void RemoveThisFeed () {
		if (this.is_selected ()) {
			moveUP ();
		}

		uint time = 300;
		this.reveal (false, time);

		var notification = MainWindow.get_default ().showNotification (_ ("Feed removed: %s").printf (m_feed.getTitle ()));
		ulong eventID = notification.dismissed.connect (() => {
			FeedReaderBackend.get_default ().removeFeed (m_feed.getFeedID ());
		});
		notification.action.connect (() => {
			notification.disconnect (eventID);
			this.reveal (true, time);
			notification.dismiss ();
		});
	}
}
