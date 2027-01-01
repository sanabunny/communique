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

public class FeedReader.SettingsDialog : Gtk.Dialog {

	private Gtk.ListBox m_serviceList;
	private Gtk.ActionBar action_bar;
	private Gtk.Stack m_stack;
	private InfoBar m_errorBar;
	private Gtk.HeaderBar m_headerbar;
	private static SettingsDialog? m_dialog = null;
	private GLib.Settings settings;

	public static SettingsDialog get_default () {
		if (m_dialog == null) {
			m_dialog = new SettingsDialog ();
		}

		return m_dialog;
	}

	private SettingsDialog () {
		this.set_transient_for (MainWindow.get_default ());
		this.set_modal (true);
		this.close_request.connect (() => {
			this.set_visible (false);
			return true;
		});
		resizable = false;

		m_headerbar = new Gtk.HeaderBar ();
		set_titlebar (m_headerbar);

		m_stack = new Gtk.Stack ();
		Utils.set_widget_margin (m_stack, 12);
		m_stack.set_transition_duration (50);
		m_stack.set_transition_type (Gtk.StackTransitionType.CROSSFADE);
		m_stack.set_halign (Gtk.Align.FILL);
		m_stack.add_titled (setup_UI (), "ui", _("General"));
		m_stack.add_titled (setup_Service (), "service", _("Share"));

		Gtk.StackSwitcher switcher = new Gtk.StackSwitcher () {
			margin_top = 12,
			halign = Gtk.Align.CENTER
		};
		switcher.set_stack (m_stack);

		m_headerbar.set_title_widget (switcher);

		var close_button = (Gtk.Button) add_button (_("Close"), Gtk.ResponseType.CLOSE);
		close_button.clicked.connect (() => {
			this.set_visible (false);
		});

	    get_content_area ().append (m_stack);
	}

	public void showDialog (string panel)
	{
		m_stack.set_visible_child_name (panel);
	}

	private Gtk.Grid setup_UI () {
		var interface_grid = new Gtk.Grid () {
			column_spacing = 12,
			row_spacing = 6
		};

		var only_feeds = new SettingsSwitch (Settings.general (), "only-feeds");
		only_feeds.changed.connect (() => {
			Settings.state ().set_strv ("expanded-categories", Utils.getDefaultExpandedCategories ());
			Settings.state ().set_string ("feedlist-selected-row", "feed -4");
			ColumnView.get_default ().newFeedList (true);
		});

		var only_unread = new SettingsSwitch (Settings.general (), "feedlist-only-show-unread");
		only_unread.changed.connect (() => {
			ColumnView.get_default ().newFeedList ();
		});

		var article_sort = new SettingsCombo (Settings.general (), "articlelist-oldest-first", {_("Newest First"), _("Oldest First")});
		article_sort.combo_changed.connect (() => {
			ColumnView.get_default ().newArticleList ();
		});

		var fontfamilly = new SettingsFont (Settings.general (), "font");
		fontfamilly.font_changed.connect (() => {
			ColumnView.get_default ().reloadArticleView ();
		});

		var font_switch = new SettingsSwitch (Settings.general (), "font-switch");
		font_switch.notify["active"].connect (() => {
			if (font_switch.active) {
				fontfamilly.sensitive = true;
			} else {
				fontfamilly.sensitive = false;
			}
		});

		interface_grid.attach (new Granite.HeaderLabel (_("Feed List")), 0, 0, 3, 1);
		interface_grid.attach (new SettingsLabel (_("Only show feeds:")), 0, 1, 1, 1);
		interface_grid.attach (only_feeds, 1, 1, 1, 1);
		interface_grid.attach (new SettingsLabel (_("Only show unread:")), 0, 2, 1, 1);
		interface_grid.attach (only_unread, 1, 2, 1, 1);
		interface_grid.attach (new Granite.HeaderLabel (_("Article List")), 0, 3, 3, 1);
		interface_grid.attach (new SettingsLabel (_("Sort articles by:")), 0, 4, 1, 1);
		interface_grid.attach (article_sort, 1, 4, 1, 1);
		interface_grid.attach (new Granite.HeaderLabel (_("Font")), 0, 5, 3, 1);
		interface_grid.attach (new SettingsLabel (_("Custom Font:")), 0, 6, 1, 1);
		interface_grid.attach (font_switch, 1, 6, 1, 1);
		interface_grid.attach (fontfamilly, 2, 6, 1, 1);

		return interface_grid;
	}

	private Gtk.Frame setup_Service () {
		m_serviceList = new Gtk.ListBox () {
			halign = Gtk.Align.CENTER,
			vexpand = true,
			hexpand = true
		};
		m_serviceList.set_selection_mode (Gtk.SelectionMode.SINGLE);
		m_serviceList.set_sort_func (sortFunc);

		action_bar = new Gtk.ActionBar ();
		action_bar.get_style_context ().add_class ("flat");

		m_errorBar = new InfoBar ("");

		// var service_scroll = new Gtk.ScrolledWindow (null, null);
		// service_scroll.expand = true;
		// service_scroll.add (m_serviceList);

		var overlay = new Gtk.Overlay ();
		overlay.set_child (m_serviceList);
		overlay.add_overlay (m_errorBar);

		// var viewport = new Gtk.Viewport (null, null);
		// viewport.get_style_context ().add_class ("servicebox");
		// viewport.add (m_serviceList);
		// service_scroll.add (viewport);

		refreshAccounts ();

		// var serviceBox = new Gtk.Box (Gtk.Orientation.VERTICAL, 5);
		// serviceBox.expand = true;
		// serviceBox.add (overlay);
		// serviceBox.add (action_bar);

		var grid = new Gtk.Grid ();
		grid.attach (overlay, 0, 0);
		grid.attach (action_bar, 0, 1);

		var frame = new Gtk.Frame (null);
		Utils.set_widget_margin (frame, 6);
		frame.set_child (grid);

		return frame;
	}

	public void refreshAccounts ()
	{
		m_serviceList.set_header_func (null);
		var children = Utils.get_widget_children (m_serviceList);
		foreach (Gtk.Widget row in children)
		{
			m_serviceList.remove (row);
			row.destroy ();
		}

		var list = Share.get_default ().getAccounts ();

		foreach (var account in list)
		{
			if (account.isSystemAccount ())
			{
				ServiceSetup row = Share.get_default ().newSystemAccount (account.getID ());
				m_serviceList.append (row);
				row.reveal (false);
			}
			else if (Share.get_default ().needSetup (account.getID ()))
			{
				ServiceSetup row = Share.get_default ().newSetup_withID (account.getID ());
				row.removeRow.connect ( () => {
					removeRow (row, m_serviceList);
				});
				m_serviceList.append (row);
				row.reveal (false);
			}
		}

		var add_box = new Gtk.Box (Gtk.Orientation.HORIZONTAL, 4);
		add_box.append (new Gtk.Image.from_icon_name ("list-add-symbolic"));
		add_box.append (new Gtk.Label (_("Add Account...")));
		var addAccount = new Gtk.Button ();
		addAccount.set_child (add_box);
		addAccount.get_style_context ().add_class ("flat");
		// m_serviceList.add (addAccount);
		action_bar.pack_start (addAccount);

		addAccount.clicked.connect ( () => {
			children = Utils.get_widget_children (m_serviceList);
			foreach (Gtk.Widget row in children)
			{
				var tmpRow = row as ServiceSetup;
				if (tmpRow != null && !tmpRow.isLoggedIn ())
				{
					Share.get_default ().refreshAccounts ();
					removeRow (tmpRow, m_serviceList);
				}
			}

			var popover = new ServiceSettingsPopover (addAccount);
			popover.newAccount.connect ( (type) => {
				ServiceSetup row = Share.get_default ().newSetup (type);
				row.showInfoBar.connect ( (text) => {
					m_errorBar.setText (text);
					m_errorBar.reveal ();
				});
				row.removeRow.connect ( () => {
					removeRow (row, m_serviceList);
				});
				m_serviceList.append (row);
				row.reveal ();
			});
		});

		m_serviceList.set_header_func (headerFunc);
	}

	public void removeRow (ServiceSetup row, Gtk.ListBox list)
	{
		row.unreveal ();
		GLib.Timeout.add (700,  () => {
			list.remove (row);
			return false;
		});
	}

	private int sortFunc (Gtk.ListBoxRow row1, Gtk.ListBoxRow row2)
	{
		var r1 = row1 as ServiceSetup;
		var r2 = row2 as ServiceSetup;

		if (r1 == null && r2 == null)
		{
			return 0;
		}
		else if (r1 == null)
		{
			return 1;
		}
		else if (r2 == null)
		{
			return -1;
		}

		if (r1.getUserName () == ""
		&& r2.getUserName () == "")
		{
			return 0;
		}
		else if (r1.getUserName () == "")
		{
			return 1;
		}
		else if (r2.getUserName () == "")
		{
			return -1;
		}

		bool sys1 = r1.isSystemAccount ();
		bool sys2 = r2.isSystemAccount ();

		if (sys1 && sys2)
		{
			return 0;
		}
		else if (sys1)
		{
			return -1;
		}

		return 1;
	}

	private void headerFunc (Gtk.ListBoxRow row, Gtk.ListBoxRow? before)
	{
		var label = new Gtk.Label (_("System Accounts"));
		label.get_style_context ().add_class ("bold");
		label.margin_top = 20;
		label.margin_bottom = 5;

		var box = new Gtk.Box (Gtk.Orientation.VERTICAL, 0);
		box.append (label);
		box.append (new Gtk.Separator (Gtk.Orientation.HORIZONTAL));

		var r1 = row as ServiceSetup;

		// this is the plus-button
		if (r1 == null)
		{
			return;
		}

		bool sys1 = r1.isSystemAccount ();

		if (before == null)
		{
			if (sys1)
			{
				row.set_header (box);
				return;
			}
			else
			{
				label.set_text (_("Connected Accounts"));
				row.set_header (box);
				return;
			}
		}


		var r2 = before as ServiceSetup;
		bool sys2 = r2.isSystemAccount ();

		if (r1 != null && r2 != null)
		{
			if (!sys1 && sys2)
			{
				label.set_text (_("Connected Accounts"));
				row.set_header (box);
			}
		}
	}

	private class SettingsLabel : Gtk.Box {
		public SettingsLabel (string text) {
			Object (orientation: Gtk.Orientation.HORIZONTAL, spacing: 0);
			var lbl = new Gtk.Label (text) {
				halign = Gtk.Align.END,
				margin_start = 12
			};
			halign = Gtk.Align.END;
			append (lbl);
		}
	}

	private class SettingsSwitch : Gtk.Box {
		private Gtk.Switch sw;
		public bool active {
			get { return sw.active; }
			set { sw.active = value; }
		}
		public signal void changed ();

		public SettingsSwitch (GLib.Settings settings, string key) {
			Object (orientation: Gtk.Orientation.HORIZONTAL, spacing: 0);
			halign = Gtk.Align.START;
			valign = Gtk.Align.CENTER;
			sw = new Gtk.Switch () {
				active = settings.get_boolean (key)
			};
			sw.notify["active"].connect (() => {
				settings.set_boolean (key, sw.active);
				notify_property ("active");
				changed ();
			});
			append (sw);
		}
	}

	private class SettingsSpin : Gtk.Box {
		public signal void spin_changed ();

		public SettingsSpin (GLib.Settings settings, string key, int min, int max, int step) {
			Object (orientation: Gtk.Orientation.HORIZONTAL, spacing: 0);
			halign = Gtk.Align.START;
			valign = Gtk.Align.CENTER;
			var spin = new Gtk.SpinButton.with_range (min, max, step) {
				value = settings.get_int (key)
			};
			spin.value_changed.connect (() => {
				settings.set_int (key, spin.get_value_as_int ());
				spin_changed ();
			});
			append (spin);
		}
	}

	private class SettingsCombo : Gtk.ComboBox {
		public signal void combo_changed ();

		public SettingsCombo (GLib.Settings settings, string key, string[] values, string? tooltip = null) {
			var liststore = new Gtk.ListStore (1, typeof (string));

			foreach (string val in values) {
				Gtk.TreeIter iter;
				liststore.append (out iter);
				liststore.set (iter, 0, val);
			}

			model = liststore;
			active = settings.get_int (key);
			var renderer = new Gtk.CellRendererText ();
			pack_start (renderer, false);
			add_attribute (renderer, "text", 0);
			changed.connect (() => {
			    int active_int = this.get_active ();
			    bool active = false;
			    if (active_int == 0) {
			        active = false;
			    } else if (active_int == 1) {
			        active = true;
			    } else if (active_int == -1) {
			        active = false;
			    }
				settings.set_boolean (key, active);
				combo_changed ();
			});
		}
	}

	private class SettingsFont : Gtk.Box {
		public signal void font_changed ();

		public SettingsFont (GLib.Settings settings, string key) {
			Object (orientation: Gtk.Orientation.HORIZONTAL, spacing: 0);
			var fb = new Gtk.FontButton ();
			var current_font = settings.get_value (key).get_maybe ();
			if (current_font != null) {
				fb.font = current_font.get_string ();
			}
			fb.use_size = false;
			fb.font_set.connect (() => {
				var new_font = new Variant.string (fb.get_font ());
				settings.set_value (key, new Variant.maybe (VariantType.STRING, new_font));
				font_changed ();
			});
			append (fb);
		}
	}

	private Gtk.Label headline (string name) {
		var headline = new Gtk.Label (name) {
			halign = Gtk.Align.START,
			xalign = 0
		};
		headline.get_style_context ().add_class (Granite.STYLE_CLASS_H4_LABEL);
		return headline;
	}
}
