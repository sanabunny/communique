/*
* SPDX-License-Identifier: GPL-3.0-or-later
* SPDX-FileCopyrightText: 2021 Your Name <singharajdeep97@gmail.com>
*/

public class FeedReader.ColumnViewHeader : Gtk.Box {

	private Gtk.HeaderBar m_headerbar_inner;
	private UpdateButton m_refresh_button;
	private Gtk.SearchEntry m_search;
	private Gtk.Button m_share_button;
	private Gtk.Button m_tag_button;
	private Gtk.Button m_print_button;
	private HoverButton m_mark_button;
	private HoverButton m_read_button;
	private Gtk.Button m_close_button;
	private SharePopover? m_sharePopover = null;
	public Gtk.Grid spacing_widget;

	public signal void refresh ();
	public signal void cancel ();
	public signal void search_term (string searchTerm);
	public signal void toggledMarked ();
	public signal void toggledRead ();
	public signal void closeArticle ();
	public signal void popClosed ();
	public signal void popOpened ();

	public ColumnViewHeader () {
		Object (orientation: Gtk.Orientation.HORIZONTAL, spacing: 0);
		hexpand = true;
		m_headerbar_inner = new Gtk.HeaderBar () {
			hexpand = true,
			title_widget = new Gtk.Grid (),
			show_title_buttons = true
		};
		this.append (m_headerbar_inner);

		bool updating = Settings.state ().get_boolean ("currently-updating");
		m_refresh_button = new UpdateButton.from_icon_name ("view-refresh-symbolic", _("Update feeds"), "<Ctrl>r", true, true);
		m_refresh_button.updating (updating);
		m_refresh_button.clicked.connect ( () => {
			if (!m_refresh_button.getStatus ()) {
				refresh ();
			}
			else {
				cancel ();
				m_refresh_button.setSensitive (false);
			}
		});

		m_search = new Gtk.SearchEntry () {
			margin_start = 5
		};
		m_search.placeholder_text = _("Search Articles");
		if (Settings.tweaks ().get_boolean ("restore-searchterm")) {
			m_search.text = Settings.state ().get_string ("search-term");
		}

		// connect after 160ms because Gtk.SearchEntry fires search_changed with 150ms delay
		// with the timeout the signal should not trigger a newList () when restoring the state at startup
		GLib.Timeout.add (160,  () => {
			m_search.search_changed.connect ( () => {
				search_term (m_search.text);
			});
			return false;
		});

		spacing_widget = new Gtk.Grid ();

		// m_header_left = new Gtk.HeaderBar () {
		// 	hexpand = true
		// };

		var share_icon = new Gtk.Image.from_icon_name ("document-export");
		var tag_icon = new Gtk.Image.from_icon_name ("tag");
		var marked_icon = new Gtk.Image.from_icon_name ("starred-symbolic");
		var unmarked_icon = new Gtk.Image.from_icon_name ("non-starred-symbolic");
		var read_icon = new Gtk.Image.from_icon_name ("mail-read");
		var unread_icon = new Gtk.Image.from_icon_name ("mail-unread");
		var close_icon = new Gtk.Image.from_icon_name ("window-close-symbolic");

		var menubutton = new Gtk.Button();
		menubutton.child = new Gtk.Image.from_icon_name("open-menu");
		// menubutton.set_use_popover(true);
		// menubutton.set_menu_model(Utils.getMenu());
		menubutton.set_tooltip_text (_("Menu"));

		var preferences_button = new Gtk.Button.with_label (_("Preferences")) {
			has_frame = false,
			halign = Gtk.Align.FILL
		};

		var shortcuts_button = new Gtk.Button.with_label (_("Shortcuts")) {
			has_frame = false,
			halign = Gtk.Align.FILL
		};

		var account_button = new Gtk.Button.with_label (_("Change Account...")) {
			has_frame = false,
			halign = Gtk.Align.FILL
		};

		var import_opml_button = new Gtk.Button.with_label (_("Import OPML File")) {
			has_frame = false,
			halign = Gtk.Align.FILL
		};

		import_opml_button.clicked.connect (() => {
			var import_dialog = new Gtk.FileChooserNative (
				_("Import From Folder"),
				MainWindow.get_default (),
				Gtk.FileChooserAction.OPEN,
				_("Import"),
				_("Cancel")
			);

			var filter = new Gtk.FileFilter ();
			filter.add_mime_type ("text/x-opml");
			import_dialog.set_filter (filter);

			import_dialog.response.connect ((resp) => {
				if (resp == Gtk.ResponseType.ACCEPT) {
					try {
						Logger.info ("selection-changed");
						var file = import_dialog.get_file ();
						uint8[] contents;
						file.load_contents (null, out contents, null);
						Logger.debug ((string) contents);
						FeedReaderBackend.get_default ().importOPML ((string) contents);
					} catch (GLib.Error e) {
						Logger.error ("AddNewDialog.importOPML: %s".printf (e.message));
					}

					ColumnView.get_default ().footerSetBusy ();
				}
				import_dialog.destroy ();
			});
			import_dialog.show ();
		});

		var menu_box = new Gtk.Box (Gtk.Orientation.VERTICAL, 3) {
			margin_top = 3,
			margin_bottom = 3
		};
		menu_box.append (import_opml_button);
		menu_box.append (new Gtk.Separator (Gtk.Orientation.HORIZONTAL));
		menu_box.append (account_button);
		menu_box.append (new Gtk.Separator (Gtk.Orientation.HORIZONTAL));
		menu_box.append (shortcuts_button);
		menu_box.append (preferences_button);

		var popover = new Gtk.Popover ();
		popover.set_parent (menubutton);
		popover.set_child (menu_box);

		menubutton.clicked.connect (() => {
			popover.popup ();
		});

		preferences_button.clicked.connect (() => {
			SettingsDialog.get_default ().showDialog ("ui");
			popover.popdown ();
		});

		shortcuts_button.clicked.connect (() => {
			new Shortcuts ();
			popover.popdown ();
		});

		account_button.clicked.connect (() => {
			MainWindow.get_default ().setupResetPage ();
			popover.popdown ();
		});

		m_mark_button = new HoverButton (unmarked_icon, marked_icon, false, "m", _("Star article"), _("Unstar article"));
		m_mark_button.sensitive = false;
		m_mark_button.clicked.connect ( () => {
			toggledMarked ();
		});
		m_read_button = new HoverButton (read_icon, unread_icon, false, "r", _("Mark as unread"), _("Mark as read"));
		m_read_button.sensitive = false;
		m_read_button.clicked.connect ( () => {
			toggledRead ();
		});

		m_close_button = new Gtk.Button ();
		m_close_button.set_child (close_icon);
		m_close_button.set_focus_on_click (false);
		m_close_button.set_tooltip_text (_ ("Close article"));
		m_close_button.sensitive = false;
		m_close_button.get_style_context ().add_class ("flat");
		m_close_button.clicked.connect ( () => {
			closeArticle ();
		});

		m_tag_button = new Gtk.Button ();
		m_tag_button.set_child (tag_icon);
		m_tag_button.set_focus_on_click (false);
		m_tag_button.set_tooltip_text (_ ("Tag article"));
		m_tag_button.sensitive = false;
		m_tag_button.get_style_context ().add_class ("flat");
		m_tag_button.clicked.connect (() => {
			popOpened ();
			var pop = new TagPopover (m_tag_button);
			pop.closed.connect ( () => {
				popClosed ();
			});
		});


		m_print_button = new Gtk.Button ();
		m_print_button.child = new Gtk.Image.from_icon_name ("printer");
		m_print_button.set_focus_on_click (false);
		m_print_button.set_tooltip_text (_ ("Print article"));
		m_print_button.sensitive = false;
		m_print_button.get_style_context ().add_class ("flat");
		m_print_button.clicked.connect ( () => {
			ColumnView.get_default ().print ();
		});


		m_share_button = new Gtk.Button ();
		m_share_button.set_child (share_icon);
		m_share_button.has_frame = false;
		m_share_button.set_focus_on_click (false);
		m_share_button.set_tooltip_text (_ ("Export or Share this article"));
		m_share_button.sensitive = false;

		var shareSpinner = new Gtk.Spinner ();
		var shareStack = new Gtk.Stack ();
		shareStack.set_transition_type (Gtk.StackTransitionType.CROSSFADE);
		shareStack.set_transition_duration (100);
		shareStack.add_named (m_share_button, "button");
		shareStack.add_named (shareSpinner, "spinner");
		shareStack.set_visible_child_name ("button");

		m_share_button.clicked.connect ( () => {
			popOpened ();
			m_sharePopover = new SharePopover (m_share_button);
			m_sharePopover.startShare.connect ( () => {
				shareStack.set_visible_child_name ("spinner");
				shareSpinner.start ();
			});
			m_sharePopover.shareDone.connect ( () => {
				shareStack.set_visible_child_name ("button");
				shareSpinner.stop ();
			});
			m_sharePopover.closed.connect ( () => {
				m_sharePopover = null;
				popClosed ();
			});
		});

		var search_grid = new Gtk.Box (Gtk.Orientation.HORIZONTAL, 0) {
			valign = Gtk.Align.CENTER
		};
		search_grid.append (m_search);

		m_headerbar_inner.pack_start (m_refresh_button);
		m_headerbar_inner.pack_start (spacing_widget);
		m_headerbar_inner.pack_start (search_grid);
		m_headerbar_inner.pack_start (m_read_button);
		m_headerbar_inner.pack_start (m_mark_button);
		m_headerbar_inner.pack_start (m_tag_button);
		m_headerbar_inner.pack_end (menubutton);
		m_headerbar_inner.pack_end (shareStack);
		m_headerbar_inner.pack_end (m_print_button);
		m_headerbar_inner.pack_end (new Gtk.Separator (Gtk.Orientation.HORIZONTAL));
		m_headerbar_inner.pack_end (new Gtk.Separator (Gtk.Orientation.HORIZONTAL));
	}

	public void set_paned_positions (int start_position, int end_position, bool start_changed = true) {
		m_search.width_request = int.max (100, end_position - start_position);
		if (start_changed) {
			int offset = m_refresh_button.get_width () + 12;
			spacing_widget.width_request = int.max (0, start_position - offset);
		}
	}

	public void showArticleButtons (bool show) {
		Logger.debug ("HeaderBar: showArticleButtons %s".printf (sensitive ? "true" : "false"));
		m_mark_button.sensitive = show;
		m_read_button.sensitive = show;
		m_close_button.sensitive = show;
		m_share_button.sensitive =  (show && FeedReaderApp.get_default ().isOnline ());
		m_print_button.sensitive = show;

		if (FeedReaderBackend.get_default ().supportTags ()
		&& Utils.canManipulateContent ()) {
			m_tag_button.sensitive =  (show && FeedReaderApp.get_default ().isOnline ());
		}
	}

	public void setMarked (ArticleStatus marked) {
		switch (marked) {
			case ArticleStatus.MARKED:
			m_mark_button.setActive (true);
			break;
			case ArticleStatus.UNMARKED:
			default:
			m_mark_button.setActive (false);
			break;
		}
	}

	public void toggleMarked () {
		m_mark_button.toggle ();
	}

	public void setRead (ArticleStatus read) {
		switch (read) {
			case ArticleStatus.UNREAD:
			m_read_button.setActive (true);
			break;
			case ArticleStatus.READ:
			default:
			m_read_button.setActive (false);
			break;
		}
	}

	public void toggleRead () {
		m_read_button.toggle ();
	}

	public void setOffline () {
		m_share_button.sensitive = false;
		if (Utils.canManipulateContent ()
		&& FeedReaderBackend.get_default ().supportTags ()) {
			m_tag_button.sensitive = false;
		}
	}

	public void setOnline () {
		if (m_mark_button.sensitive) {
			m_share_button.sensitive = true;
			if (Utils.canManipulateContent ()
			&& FeedReaderBackend.get_default ().supportTags ()) {
				m_tag_button.sensitive = true;
			}
		}
	}

	public void refreshSahrePopover () {
		if (m_sharePopover == null) {
			return;
		}

		m_sharePopover.refreshList ();
	}

	public void setRefreshButton (bool status) {
		m_refresh_button.updating (status, false);
	}

	public void setButtonsSensitive (bool sensitive) {
		Logger.debug ("HeaderBar: setButtonsSensitive %s".printf (sensitive ? "true" : "false"));
		// m_modeButton.sensitive = sensitive;
		m_refresh_button.setSensitive (sensitive);
		m_search.sensitive = sensitive;
	}

	public bool searchFocused () {
		return m_search.has_focus;
	}

	public void focusSearch () {
		m_search.grab_focus ();
	}

	public void updateSyncProgress (string progress) {
		m_refresh_button.setProgress (progress);
	}

	public void saveState (ref InterfaceState state) {
		state.setSearchTerm (m_search.text);
		// state.setArticleListState (m_state);
	}
	public void setTitle (string title) {
		MainWindow.get_default ().set_title (title);
	}
	public void clearTitle () {
		MainWindow.get_default ().set_title ("Communique");
	}
}
