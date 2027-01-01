/*
* SPDX-License-Identifier: GPL-3.0-or-later
* SPDX-FileCopyrightText: 2021 Your Name <singharajdeep97@gmail.com>
*/

public class FeedReader.CategoryRow : Gtk.ListBoxRow {

	private Gtk.Box m_box;
	private string m_name;
	private Gtk.Label m_label;
	private Gtk.Box m_eventBox;
	private Gtk.Box m_expandBox;
	private Gtk.Box m_unreadBox;
	private bool m_unreadActive = false;
	private Gtk.Revealer m_revealer;
	private Gtk.Label m_unread;
	private uint m_unread_count;
	private string m_categorieID;
	private string m_parentID;
	private int m_orderID;
	private int m_level;
	private Gtk.Image m_icon_expanded;
	private Gtk.Image m_icon_collapsed;
	private Gtk.Stack m_stack;
	private double m_opacity = 0.8;
	private bool m_collapsed;
	private bool m_exists = true;
	private bool m_hovered = false;
	private bool m_unreadHovered = false;
	private Gtk.Stack m_unreadStack;
	public signal void collapse (bool collapse, string catID, bool selectParent);
	public signal void setAsRead (FeedListType type, string id);
	public signal void moveUP ();
	public signal void deselectRow ();
	public signal void removeRow ();
	public signal void row_drag_begin ();
	public signal void row_drag_end ();

	public CategoryRow (string name, string categorieID, int orderID, uint unread_count, string parentID, int level, bool expanded) {
		// this.get_style_context ().add_class ("fr-sidebar-row");
		m_level = level;
		m_parentID = parentID;
		m_orderID = orderID;
		m_collapsed = !expanded;
		m_name = name;
		m_categorieID = categorieID;
		m_unread_count = unread_count;
		var rowhight = 30;
		m_box = new Gtk.Box (Gtk.Orientation.HORIZONTAL, 0) {
			margin_top = 2,
			margin_bottom = 2
		};


		m_icon_collapsed = new Gtk.Image.from_icon_name ("pan-end-symbolic");
		// m_icon_collapsed.get_style_context ().add_class ("fr-sidebar-symbolic");
		m_icon_collapsed.opacity = m_opacity;

		m_icon_expanded = new Gtk.Image.from_icon_name ("pan-down-symbolic");
		// m_icon_expanded.get_style_context ().add_class ("fr-sidebar-symbolic");
		m_icon_expanded.opacity = m_opacity;



		m_stack = new Gtk.Stack () {
			halign = Gtk.Align.CENTER,
			hexpand = true
		};
		m_stack.set_transition_type (Gtk.StackTransitionType.NONE);
		m_stack.set_transition_duration (0);
		m_stack.add_named (m_icon_expanded, "expanded");
		m_stack.add_named (m_icon_collapsed, "collapsed");

		m_expandBox = new Gtk.Box (Gtk.Orientation.HORIZONTAL, 0);
		m_expandBox.margin_start = (level-1) * 24;
		m_expandBox.append (m_stack);
		m_expandBox.set_size_request (32, 0);
		var expand_click = new Gtk.GestureClick ();
		expand_click.set_button (1);
		expand_click.pressed.connect ((n_press, x, y) => {
			if (n_press == 1) {
				expand_collapse ();
			}
		});
		m_expandBox.add_controller (expand_click);
		var expand_motion = new Gtk.EventControllerMotion ();
		expand_motion.enter.connect ((x, y) => {
			onExpandEnter ();
		});
		expand_motion.leave.connect (() => {
			onExpandLeave ();
		});
		m_expandBox.add_controller (expand_motion);

		m_label = new Gtk.Label (m_name) {
			halign = Gtk.Align.START,
			hexpand = true
		};
		m_label.get_style_context ().add_class (Granite.STYLE_CLASS_H4_LABEL);
		m_label.set_ellipsize (Pango.EllipsizeMode.END);

		m_unread = new Gtk.Label ("") {
			valign = Gtk.Align.CENTER
		};
		m_unread.get_style_context ().add_class (Granite.STYLE_CLASS_BADGE);

		m_unreadStack = new Gtk.Stack ();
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

		m_box.hexpand = true;
		m_box.append (m_expandBox);
		m_box.append (m_label);
		m_box.append (m_unreadBox);

		m_eventBox = new Gtk.Box (Gtk.Orientation.HORIZONTAL, 0);
		if (m_categorieID != CategoryID.MASTER.to_string ()
		&& m_categorieID != CategoryID.TAGS.to_string ())
		{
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

		set_unread_count (m_unread_count);

		if (m_collapsed)
		{
			m_stack.set_visible_child_name ("collapsed");
		}
		else
		{
			m_stack.set_visible_child_name ("expanded");
		}

		if (Utils.canManipulateContent ())
		{
			if (m_categorieID != CategoryID.MASTER.to_string ()
			&& m_categorieID != CategoryID.TAGS.to_string ())
			{
				var drop_target = new Gtk.DropTarget (typeof (string), Gdk.DragAction.MOVE);
				drop_target.enter.connect ((x, y) => {
					this.set_state_flags (Gtk.StateFlags.PRELIGHT, false);
					return Gdk.DragAction.MOVE;
				});
				drop_target.leave.connect (() => {
					this.unset_state_flags (Gtk.StateFlags.PRELIGHT);
				});
				drop_target.drop.connect ((val, x, y) => {
					this.unset_state_flags (Gtk.StateFlags.PRELIGHT);
					return onDragDataReceived (val.get_string (), true);
				});
				this.add_controller (drop_target);

				if (FeedReaderBackend.get_default ().supportMultiLevelCategories ())
				{
					var drag_source = new Gtk.DragSource ();
					drag_source.set_actions (Gdk.DragAction.MOVE);
					drag_source.prepare.connect ((x, y) => {
						Logger.debug ("categoryRow: drag prepare");
						var val = GLib.Value (typeof (string));
						val.set_string ("cat:" + m_categorieID);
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
			else if (m_categorieID == CategoryID.MASTER.to_string ())
			{
				var drop_target = new Gtk.DropTarget (typeof (string), Gdk.DragAction.MOVE);
				drop_target.enter.connect ((x, y) => {
					this.set_state_flags (Gtk.StateFlags.PRELIGHT, false);
					return Gdk.DragAction.MOVE;
				});
				drop_target.leave.connect (() => {
					this.unset_state_flags (Gtk.StateFlags.PRELIGHT);
				});
				drop_target.drop.connect ((val, x, y) => {
					this.unset_state_flags (Gtk.StateFlags.PRELIGHT);
					return onDragDataReceived (val.get_string (), false);
				});
				this.add_controller (drop_target);
			}
		}
	}

	~CategoryRow ()
	{
		activateUnreadEventbox (false);
	}

	//------------- Drag Target Functions ----------------------------------------------

	private bool onDragDataReceived (string? payload, bool accept_feeds)
	{
		Logger.debug ("categoryRow: onDragDataReceived");

		if (payload == null)
		{
			return false;
		}

		if (payload.has_prefix ("feed:") && accept_feeds)
		{
			string dataString = payload.substring ("feed:".length);
			string[] data = dataString.split (",");
			if (data.length < 2)
			{
				return false;
			}
			string feedID = data[0];
			string currentCat = data[1];

			if (m_categorieID == CategoryID.NEW.to_string ())
			{
				showRenamePopover (feedID, currentCat);
				return true;
			}

			Logger.debug ("drag feedID: " + feedID + " currentCat: " + currentCat);
			if (currentCat == m_categorieID)
			{
				Logger.debug ("categoryRow: drag current parent -> reject");
				return false;
			}

			FeedReaderBackend.get_default ().moveFeed (feedID, currentCat, m_categorieID);
			return true;
		}
		else if (payload.has_prefix ("cat:"))
		{
			string catID = payload.substring ("cat:".length);

			if (m_categorieID == CategoryID.NEW.to_string ())
			{
				showRenamePopover (catID);
				return true;
			}

			Logger.debug ("drag catID: " + catID);
			if (catID == m_categorieID)
			{
				Logger.debug ("categoryRow: drag on self -> reject");
				return false;
			}

			FeedReaderBackend.get_default ().moveCategory (catID, m_categorieID);
			return true;
		}

		return false;
	}

	private void onClick (double x, double y) {
		if (!Utils.canManipulateContent ()) {
			return;
		}

		var actions = new GLib.SimpleActionGroup ();

		var mark_as_read_action = new GLib.SimpleAction ("mark-as-read", null);
		mark_as_read_action.activate.connect (() => {
			setAsRead (FeedListType.CATEGORY, m_categorieID);
		});
		actions.add_action (mark_as_read_action);

		var rename_action = new GLib.SimpleAction ("rename", null);
		rename_action.activate.connect (() => {
			showRenamePopover ();
		});
		actions.add_action (rename_action);

		var remove_action = new GLib.SimpleAction ("remove", null);
		remove_action.activate.connect (() => {
			bool wasExpanded = false;

			if (!m_collapsed) {
				wasExpanded = true;
				expand_collapse ();
			}

			if (this.is_selected ()) {
				moveUP ();
			}

			uint time = 300;
			this.reveal (false, time);

			string text = _ ("Category \"%s\" removed").printf (m_name);
			var notification = MainWindow.get_default ().showNotification (text);
			ulong eventID = notification.dismissed.connect ( () => {
				FeedReaderBackend.get_default ().removeCategory (m_categorieID);
			});
			notification.action.connect ( () => {
				notification.disconnect (eventID);
				this.reveal (true, time);
				if (wasExpanded) {
					expand_collapse ();
				}
				notification.dismiss ();
			});
		});
		actions.add_action (remove_action);

		var remove_with_feeds_action = new GLib.SimpleAction ("remove-with-feeds", null);
		remove_with_feeds_action.activate.connect (() => {
			if (!m_collapsed) {
				expand_collapse ();
			}

			if (this.is_selected ()) {
				moveUP ();
			}

			uint time = 300;
			this.reveal (false, time);
			GLib.Timeout.add (time, () => {
				FeedReaderBackend.get_default ().removeCategoryWithChildren (m_categorieID);
				return false;
			});
		});
		actions.add_action (remove_with_feeds_action);

		this.insert_action_group ("row", actions);

		var menu = new GLib.Menu ();
		if (m_unread_count != 0) {
			var read_section = new GLib.Menu ();
			read_section.append (_("Mark as read"), "row.mark-as-read");
			menu.append_section (null, read_section);
		}
		var manage_section = new GLib.Menu ();
		manage_section.append (_("Rename"), "row.rename");
		manage_section.append (_("Remove"), "row.remove");
		manage_section.append (_("Remove with feeds"), "row.remove-with-feeds");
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

	private void showRenamePopover (string? id1 = null, string? id2 = null)
	{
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
			if (m_categorieID != CategoryID.NEW.to_string ())
			{
				FeedReaderBackend.get_default ().renameCategory (m_categorieID, renameEntry.get_text ());
			}
			else if (id1 != null)
			{
				Logger.debug ("categoryRow: create new Category " + renameEntry.get_text ());
				m_categorieID = FeedReaderBackend.get_default ().addCategory (renameEntry.get_text (), "", true);

				if (id2 == null) // move category
				{
					FeedReaderBackend.get_default ().moveCategory (id1, m_categorieID);
				}
				else // move feed
				{
					FeedReaderBackend.get_default ().moveFeed (id1, id2, m_categorieID);
				}
			}

			popRename.popdown ();
		});

		string label = _ ("Rename");
		if (m_categorieID == CategoryID.NEW.to_string () && id1 != null)
		{
			label = _ ("add");
		}

		var renameButton = new Gtk.Button.with_label (label);
		renameButton.get_style_context ().add_class ("suggested-action");
		renameButton.clicked.connect ( () => {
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

	private void onUnreadClick ()
	{
		if (!m_unreadActive)
		{
			return;
		}
		if (m_unreadHovered && m_unread_count > 0)
		{
			setAsRead (FeedListType.CATEGORY, m_categorieID);
		}
	}

	private void onUnreadEnter ()
	{
		if (!m_unreadActive)
		{
			return;
		}
		m_unreadHovered = true;
		if (m_unread_count > 0)
		{
			m_unreadStack.set_visible_child_name ("mark");
		}
	}

	private void onUnreadLeave ()
	{
		if (!m_unreadActive)
		{
			return;
		}
		m_unreadHovered = false;
		if (m_unread_count > 0)
		{
			m_unreadStack.set_visible_child_name ("unreadCount");
		}
		else
		{
			m_unreadStack.set_visible_child_name ("nothing");
		}
	}

	public bool expand_collapse (bool selectParent = true)
	{
		if (m_collapsed)
		{
			m_collapsed = false;
			m_stack.set_visible_child_name ("expanded");
		}
		else
		{
			m_collapsed = true;
			m_stack.set_visible_child_name ("collapsed");
		}

		collapse (m_collapsed, m_categorieID, selectParent);
		return true;
	}

	private void onExpandEnter ()
	{
		m_hovered = true;
		m_icon_expanded.opacity = 1.0;
		m_icon_collapsed.opacity = 1.0;
	}

	private void onExpandLeave ()
	{
		m_hovered = false;
		m_icon_expanded.opacity = m_opacity;
		m_icon_collapsed.opacity = m_opacity;
	}

	public void set_unread_count (uint unread_count)
	{
		m_unread_count = unread_count;

		if (m_unread_count > 0 && !m_unreadHovered)
		{
			m_unreadStack.set_visible_child_name ("unreadCount");
			m_unread.set_text (m_unread_count.to_string ());
		}
		else if (!m_unreadHovered)
		{
			m_unreadStack.set_visible_child_name ("nothing");
		}
		else
		{
			m_unreadStack.set_visible_child_name ("mark");
		}
	}

	public void upUnread ()
	{
		set_unread_count (m_unread_count+1);
	}

	public void downUnread ()
	{
		if (m_unread_count > 0)
		{
			set_unread_count (m_unread_count-1);
		}
	}

	public string getID ()
	{
		return m_categorieID;
	}

	public string getName ()
	{
		return m_name;
	}

	public string getParent ()
	{
		return m_parentID;
	}

	public int getOrder ()
	{
		return m_orderID;
	}

	public int getLevel ()
	{
		return m_level;
	}

	public void setExist (bool exists)
	{
		m_exists = exists;
	}

	public bool doesExist ()
	{
		return m_exists;
	}

	public bool isExpanded ()
	{
		return !m_collapsed;
	}

	public uint getUnreadCount ()
	{
		return m_unread_count;
	}

	public bool isRevealed ()
	{
		return m_revealer.get_reveal_child ();
	}

	public void reveal (bool reveal, uint duration = 500)
	{
		if (!reveal && this.is_selected ())
		{
			deselectRow ();
		}

		m_revealer.set_transition_duration (duration);
		m_revealer.set_reveal_child (reveal);
	}

	public void activateUnreadEventbox (bool activate) {
		m_unreadActive = activate;
	}

}
