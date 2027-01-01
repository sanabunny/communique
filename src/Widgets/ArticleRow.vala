/*
* SPDX-License-Identifier: GPL-3.0-or-later
* SPDX-FileCopyrightText: 2021 Your Name <singharajdeep97@gmail.com>
*/

public class FeedReader.ArticleRow : Gtk.ListBoxRow {

	private Article m_article;
	private Gtk.Label m_label;
	private Gtk.Image m_icon;
	private Gtk.Revealer m_revealer;
	private Gtk.Box m_eventBox;
	private Gtk.Box m_unread_eventbox;
	private Gtk.Box m_marked_eventbox;
	private Gtk.Stack m_unread_stack;
	public Gtk.Stack m_marked_stack;
	private bool m_updated = false;
	private bool m_hovering_unread = false;
	private bool m_hovering_marked = false;
	private bool m_hovering_row = false;
	private bool m_populated = false;
	public signal void rowStateChanged (ArticleStatus status);
	public signal void row_drag_begin ();
	public signal void row_drag_end ();
	public signal void row_drag_failed ();

	public ArticleRow (Article article) {
		m_article = article;

		m_revealer = new Gtk.Revealer ();
		m_revealer.set_transition_type (Gtk.RevealerTransitionType.SLIDE_DOWN);
		m_revealer.set_reveal_child (false);
		this.set_size_request (0, 88);
		this.set_child (m_revealer);

		populate ();
	}

	~ArticleRow () {
	}

	private void populate () {
		m_unread_stack = new Gtk.Stack ();
		m_marked_stack = new Gtk.Stack ();
		m_unread_stack.set_transition_type (Gtk.StackTransitionType.CROSSFADE);
		m_marked_stack.set_transition_type (Gtk.StackTransitionType.CROSSFADE);
		m_unread_stack.set_transition_duration (50);
		m_marked_stack.set_transition_duration (50);

		m_label = new Gtk.Label (null);
		m_label.get_style_context ().add_class (Granite.STYLE_CLASS_H3_LABEL);
		m_label.set_markup (m_article.getTitle ());
		m_label.set_wrap_mode (Pango.WrapMode.WORD);
		m_label.set_wrap (true);
		m_label.set_lines (2);
		if (m_article.getUnread () == ArticleStatus.UNREAD) {
			m_label.get_style_context ().add_class ("headline-unread");
			m_label.get_style_context ().add_class (Granite.STYLE_CLASS_ACCENT);
		} else {
			m_label.get_style_context ().add_class ("headline-read");
			m_label.get_style_context ().remove_class (Granite.STYLE_CLASS_ACCENT);
		}

		m_label.set_ellipsize (Pango.EllipsizeMode.END);
		m_label.xalign = 0.0f;
		m_label.yalign = 0.2f;
		m_label.set_tooltip_text (m_article.getTitle ());

		var icon_box = new Gtk.Box (Gtk.Orientation.VERTICAL, 4) {
			valign = Gtk.Align.CENTER,
			margin_start = 6,
			margin_end = 4
		};
		icon_box.set_size_request (18, 0);

		var marked_icon = new Gtk.Image.from_icon_name ("starred");
		var unread_icon = new Gtk.Image.from_icon_name ("mail-unread-symbolic") {
			tooltip_markup = Granite.markup_accel_tooltip ({"r"}, _ ("Mark as read"))
		};
		unread_icon.get_style_context ().add_class (Granite.STYLE_CLASS_ACCENT);

		var unmarked_icon = new Gtk.Image.from_icon_name ("non-starred-symbolic") {
			tooltip_markup = Granite.markup_accel_tooltip ({"m"}, _ ("Unstar article"))
		};
		var read_icon = new Gtk.Image.from_icon_name ("mail-read-symbolic") {
			tooltip_markup = Granite.markup_accel_tooltip ({"r"}, _ ("Mark as unread"))
		};
		read_icon.get_style_context ().add_class (Granite.STYLE_CLASS_ACCENT);

		m_unread_stack.add_named (unread_icon, "unread");
		m_unread_stack.add_named (read_icon, "read");
		m_unread_stack.add_named (new Gtk.Label (""), "empty");
		m_marked_stack.add_named (marked_icon, "marked");
		m_marked_stack.add_named (unmarked_icon, "unmarked");
		m_marked_stack.add_named (new Gtk.Label (""), "empty");

		m_unread_eventbox = new Gtk.Box (Gtk.Orientation.HORIZONTAL, 0);
		m_unread_eventbox.set_size_request (16, 16);
		m_unread_eventbox.append (m_unread_stack);
		if (m_article.getUnread () == ArticleStatus.UNREAD) {
			m_unread_stack.set_visible_child_name ("unread");
		} else if (m_article.getUnread () == ArticleStatus.READ) {
			m_unread_stack.set_visible_child_name ("empty");
		} else {
			Logger.warning ("ArticleRow: id %s - unread status undefined %i".printf (m_article.getArticleID (), m_article.getUnread ()));
		}

		var unread_motion = new Gtk.EventControllerMotion ();
		unread_motion.enter.connect ((x, y) => {
			unreadIconEnter ();
		});
		unread_motion.leave.connect (() => {
			unreadIconLeave ();
		});
		m_unread_eventbox.add_controller (unread_motion);

		var unread_click = new Gtk.GestureClick ();
		unread_click.set_button (1);
		unread_click.pressed.connect ((n_press, x, y) => {
			if (n_press == 1) {
				unreadIconClicked ();
			}
		});
		m_unread_eventbox.add_controller (unread_click);


		m_marked_eventbox = new Gtk.Box (Gtk.Orientation.HORIZONTAL, 0);
		m_marked_eventbox.set_size_request (16, 16);
		m_marked_eventbox.append (m_marked_stack);
		if (m_article.getMarked () == ArticleStatus.MARKED) {
			m_marked_stack.set_visible_child_name ("marked");
		} else if (m_article.getMarked () == ArticleStatus.UNMARKED) {
			m_marked_stack.set_visible_child_name ("empty");
		} else {
			Logger.warning ("ArticleRow: id %s - unread status undefined %i".printf (m_article.getArticleID (), m_article.getMarked ()));
		}

		var marked_motion = new Gtk.EventControllerMotion ();
		marked_motion.enter.connect ((x, y) => {
			markedIconEnter ();
		});
		marked_motion.leave.connect (() => {
			markedIconLeave ();
		});
		m_marked_eventbox.add_controller (marked_motion);

		var marked_click = new Gtk.GestureClick ();
		marked_click.set_button (1);
		marked_click.pressed.connect ((n_press, x, y) => {
			if (n_press == 1) {
				markedIconClicked ();
			}
		});
		m_marked_eventbox.add_controller (marked_click);

		m_icon = createFavIcon ();
		m_icon.pixel_size = 16;
		m_icon.vexpand = false;
		m_icon.valign = Gtk.Align.CENTER;

		m_marked_eventbox.margin_top = 2;
		m_marked_eventbox.margin_bottom = 2;

		icon_box.append (m_unread_eventbox);
		icon_box.append (m_marked_eventbox);

		string short_preview = "";

		if (m_article.getPreview () != "") {
			if (m_article.getPreview ().length > 300) {
				short_preview = m_article.getPreview ().slice (0, 300);
				short_preview = short_preview.slice (0, short_preview.last_index_of (" "));
				short_preview = short_preview.strip ();
			} else {
				short_preview = m_article.getPreview ();
			}
		}


		var body_label = new Gtk.Label (null);
		body_label.set_markup (short_preview);
		body_label.opacity = 0.7;
		body_label.xalign = 0.0f;
		body_label.yalign = 0.0f;
		body_label.set_ellipsize (Pango.EllipsizeMode.END);
		body_label.set_wrap_mode (Pango.WrapMode.WORD_CHAR);
		body_label.set_wrap (true);
		body_label.set_lines (2);

		var feed = DataBase.readOnly ().read_feed (m_article.getFeedID ());
		var feedLabel = new Gtk.Label (null) {
			valign = Gtk.Align.CENTER,
			halign = Gtk.Align.START,
			hexpand = true
		};
		if (feed != null) {
			feedLabel.set_markup (feed.getTitle ());
		}
		feedLabel.get_style_context ().add_class (Granite.STYLE_CLASS_H4_LABEL);
		feedLabel.get_style_context ().add_class ("dim-label");
		feedLabel.set_ellipsize (Pango.EllipsizeMode.END);
		var dateLabel = new Gtk.Label (m_article.getDateNice ());
		dateLabel.get_style_context ().add_class ("dim-label");
		dateLabel.halign = Gtk.Align.END;
		dateLabel.xalign = 1.0f;
		dateLabel.yalign = 0.5f;
		var date_box = new Gtk.Box (Gtk.Orientation.HORIZONTAL, 6);
		date_box.append (m_icon);
		date_box.append (feedLabel);
		date_box.append (dateLabel);


		var text_box = new Gtk.Box (Gtk.Orientation.VERTICAL, 3) {
			hexpand = true
		};
		text_box.margin_end = 10;
		text_box.margin_top = 8;
		text_box.margin_bottom = 8;
		text_box.append (date_box);
		text_box.append (m_label);
		text_box.append (body_label);

		var box = new Gtk.Box (Gtk.Orientation.HORIZONTAL, 0) {
			hexpand = true
		};
		box.append (icon_box);
		box.append (text_box);

		m_eventBox = new Gtk.Box (Gtk.Orientation.HORIZONTAL, 0);
		m_eventBox.append (box);

		var row_motion = new Gtk.EventControllerMotion ();
		row_motion.enter.connect ((x, y) => {
			rowEnter ();
		});
		row_motion.leave.connect (() => {
			rowLeave ();
		});
		m_eventBox.add_controller (row_motion);

		var row_click = new Gtk.GestureClick ();
		row_click.set_button (0);
		row_click.pressed.connect ((n_press, x, y) => {
			rowClick (row_click.get_current_button (), n_press, x, y);
		});
		m_eventBox.add_controller (row_click);

		// Make the this widget a DnD source.
		if (!Settings.general ().get_boolean ("only-feeds")
			&& FeedReaderBackend.get_default ().isOnline ()
		&& FeedReaderBackend.get_default ().supportTags ()) {
			var drag_source = new Gtk.DragSource ();
			drag_source.set_actions (Gdk.DragAction.COPY);
			drag_source.prepare.connect ((x, y) => {
				Logger.debug ("ArticleRow: drag prepare");
				var val = GLib.Value (typeof (string));
				val.set_string ("article:" + m_article.getArticleID ());
				return new Gdk.ContentProvider.for_value (val);
			});
			drag_source.drag_begin.connect ((drag) => {
				row_drag_begin ();
			});
			drag_source.drag_end.connect ((drag, delete_data) => {
				row_drag_end ();
			});
			drag_source.drag_cancel.connect ((drag, reason) => {
				row_drag_failed ();
				return false;
			});
			this.add_controller (drag_source);
		}

		m_revealer.set_child (m_eventBox);
		m_populated = true;
		// return false;
	}

	private Gtk.Image createFavIcon () {
		var icon = new Gtk.Image.from_icon_name ("feed-rss-symbolic");

		Feed? feed = DataBase.readOnly ().read_feed (m_article.getFeedID ());
		var favicon = FavIcon.for_feed (feed);
		favicon.get_surface.begin ( (obj, res) => {
			var texture = favicon.get_surface.end (res);
			if (texture != null) {
				icon.set_from_paintable (texture);
			}
		});
		ulong handler_id = favicon.surface_changed.connect ( (feed, texture) => {
			icon.set_from_paintable (texture);
		});
		icon.destroy.connect ( () => {
			favicon.disconnect (handler_id);
		});

		return icon;
	}

	private void rowEnter () {
		m_hovering_row = true;

		switch (m_article.getUnread ()) {
			case ArticleStatus.READ:
			m_unread_stack.set_visible_child_name ("read");
			break;
			case ArticleStatus.UNREAD:
			m_unread_stack.set_visible_child_name ("unread");
			break;
		}

		switch (m_article.getMarked ()) {
			case ArticleStatus.MARKED:
			m_marked_stack.set_visible_child_name ("marked");
			break;
			case ArticleStatus.UNMARKED:
			m_marked_stack.set_visible_child_name ("unmarked");
			break;
		}
	}

	private void rowLeave () {
		m_hovering_row = false;

		switch (m_article.getUnread ()) {
			case ArticleStatus.READ:
			m_unread_stack.set_visible_child_name ("empty");
			break;
			case ArticleStatus.UNREAD:
			m_unread_stack.set_visible_child_name ("unread");
			break;
		}

		switch (m_article.getMarked ()) {
			case ArticleStatus.MARKED:
			m_marked_stack.set_visible_child_name ("marked");
			break;
			case ArticleStatus.UNMARKED:
			m_marked_stack.set_visible_child_name ("empty");
			break;
		}
	}

	private void rowClick (uint button, int n_press, double x, double y) {
		switch (button) {
			//if double left clicked, open the article in an external browser:
			case 1:
			if (n_press != 2) {
				return;
			}

			try{
				Gtk.show_uri (MainWindow.get_default (), m_article.getURL (), Gdk.CURRENT_TIME);
			} catch (GLib.Error e) {
				Logger.debug ("could not open the link in an external browser: %s".printf (e.message));
			}
			break;

			//If right clicked, show context menu:
			case 3:
			this.onRightClick (x, y);
			break;

			default:
			break;
		}
	}

	private void onRightClick (double x, double y) {
		var actions = new GLib.SimpleActionGroup ();
		var copy_url_action = new GLib.SimpleAction ("copy-url", null);
		copy_url_action.activate.connect ( () => {
			copyArticleURL (m_article.getArticleID ());
		});
		actions.add_action (copy_url_action);
		this.insert_action_group ("row", actions);

		var menu = new GLib.Menu ();
		menu.append (_ ("Copy article URL"), "row.copy-url");

		var popover = new Gtk.PopoverMenu.from_model (menu);
		popover.set_parent (this);
		popover.has_arrow = false;
		popover.set_pointing_to ({ (int) x, (int) y, 1, 1 });
		popover.closed.connect (() => {
			popover.unparent ();
		});
		popover.popup ();
	}


	private void unreadIconClicked () {
		toggleUnread ();
		rowStateChanged (m_article.getUnread ());
	}

	public ArticleStatus toggleUnread () {
		var view = ColumnView.get_default ();
		Article? selectedArticle = ColumnView.get_default ().getSelectedArticle ();

		switch (m_article.getUnread ()) {
			case ArticleStatus.READ:
			updateUnread (ArticleStatus.UNREAD);
			break;
			case ArticleStatus.UNREAD:
			updateUnread (ArticleStatus.READ);
			break;
		}

		if (selectedArticle != null && selectedArticle.getArticleID () == m_article.getArticleID ()) {
			view.getHeader ().setRead (m_article.getUnread ());
		}

		FeedReaderBackend.get_default ().updateArticleRead (m_article);
		return m_article.getUnread ();
	}

	public void updateUnread (ArticleStatus unread) {
		if (m_article.getUnread () != unread) {
			m_article.setUnread (unread);
			if (m_populated) {
				if (m_article.getUnread () == ArticleStatus.UNREAD) {
					m_label.get_style_context ().remove_class ("headline-read");
					m_label.get_style_context ().add_class ("headline-unread");
					m_label.get_style_context ().add_class (Granite.STYLE_CLASS_ACCENT);
					m_unread_stack.set_visible_child_name ("unread");
				} else {
					m_label.get_style_context ().remove_class ("headline-unread");
					m_label.get_style_context ().add_class ("headline-read");
					m_label.get_style_context ().remove_class (Granite.STYLE_CLASS_ACCENT);
					if (m_hovering_row) {
						m_unread_stack.set_visible_child_name ("read");
					} else {
						m_unread_stack.set_visible_child_name ("empty");
					}
				}
			}
		}
	}

	private void unreadIconEnter () {
		m_hovering_unread = true;
		if (m_article.getUnread () == ArticleStatus.READ) {
			m_unread_stack.set_visible_child_name ("unread");
		} else if (m_article.getUnread () == ArticleStatus.UNREAD) {
			m_unread_stack.set_visible_child_name ("read");
		}
	}

	private void unreadIconLeave () {
		m_hovering_unread = false;
		if (m_article.getUnread () == ArticleStatus.READ) {
			m_unread_stack.set_visible_child_name ("read");
		} else {
			m_unread_stack.set_visible_child_name ("unread");
		}
	}

	private void markedIconClicked () {
		toggleMarked ();
		rowStateChanged (m_article.getMarked ());
	}

	public ArticleStatus toggleMarked () {
		var view = ColumnView.get_default ();
		Article? selectedArticle = ColumnView.get_default ().getSelectedArticle ();

		switch (m_article.getMarked ()) {
			case ArticleStatus.MARKED:
			updateMarked (ArticleStatus.UNMARKED);
			break;
			case ArticleStatus.UNMARKED:
			updateMarked (ArticleStatus.MARKED);
			break;
		}

		if (selectedArticle != null && selectedArticle.getArticleID () == m_article.getArticleID ()) {
			view.getHeader ().setMarked (m_article.getMarked ());
		}

		FeedReaderBackend.get_default ().updateArticleMarked (m_article);
		return m_article.getMarked ();
	}

	public void updateMarked (ArticleStatus marked) {
		if (m_article.getMarked () != marked) {
			m_article.setMarked (marked);
			switch (m_article.getMarked ()) {
				case ArticleStatus.MARKED:
				m_marked_stack.set_visible_child_name ("marked");
				break;

				case ArticleStatus.UNMARKED:
				if (m_hovering_row) {
					m_marked_stack.set_visible_child_name ("unmarked");
				} else {
					m_marked_stack.set_visible_child_name ("empty");
				}
				break;
			}
		}
	}

	private void markedIconEnter () {
		m_hovering_marked = true;
		if (m_article.getMarked () == ArticleStatus.UNMARKED) {
			m_marked_stack.set_visible_child_name ("marked");
		} else if (m_article.getMarked () == ArticleStatus.MARKED) {
			m_marked_stack.set_visible_child_name ("unmarked");
		}
	}


	private void markedIconLeave () {
		m_hovering_marked = false;
		if (m_article.getMarked () == ArticleStatus.UNMARKED) {
			m_marked_stack.set_visible_child_name ("unmarked");
		} else if (m_article.getMarked () == ArticleStatus.MARKED) {
			m_marked_stack.set_visible_child_name ("marked");
		}
	}

	public Article getArticle () {
		return m_article;
	}

	public string getName () {
		return m_article.getTitle ();
	}

	public string getID () {
		return m_article.getArticleID ();
	}

	public GLib.DateTime getDate ()	{
		return m_article.getDate ();
	}

	public string getDateStr ()	{
		return m_article.getDate ().format ("%Y-%m-%d %H:%M:%S");
	}

	public bool getUpdated () {
		return m_updated;
	}

	public void setUpdated (bool updated) {
		m_updated = updated;
	}

	public bool isHoveringUnread () {
		return m_hovering_unread;
	}

	public bool isHoveringMarked () {
		return m_hovering_marked;
	}

	public string getURL () {
		return m_article.getURL ();
	}

	public void copyArticleURL (string article_id) {
		/*
		Copy selected article url to clipboard
		*/
		if (article_id != "") {
			Article? article = DataBase.readOnly ().read_article (article_id);
			if (article != null) {
				string article_url = article.getURL ();
				Gdk.Display.get_default ().get_clipboard ().set_text (article_url);
			}
		}
	}

	public void reveal (bool reveal, uint duration = 500) {
		if (!reveal) {
			this.set_size_request (0, 0);
		}
		m_revealer.set_transition_duration (duration);
		m_revealer.set_reveal_child (reveal);
	}

	public bool isRevealed () {
		return m_revealer.get_child_revealed ();
	}

	public bool isBeingRevealed () {
		return m_revealer.get_reveal_child ();
	}

	public bool hasTag (string tagID) {
		foreach (string tag in m_article.getTagIDs ()) {
			if (tag == tagID) {
				return true;
			}
		}

		return false;
	}

	public void removeTag (string tagID) {
		m_article.getTagIDs ().remove (tagID);
	}

	public int getSortID () {
		return m_article.getSortID ();
	}

	public bool haveMedia () {
		return m_article.haveMedia ();
	}
}
