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

public class FeedReader.SharePopover : Gtk.Popover {

	private Gtk.Box main_grid;
	private Gtk.Stack m_stack;
	public signal void startShare ();
	public signal void shareDone ();

	public SharePopover (Gtk.Widget widget) {
		main_grid = new Gtk.Box (Gtk.Orientation.VERTICAL, 0) {
			margin_top = 3,
			margin_bottom = 3
		};
		refreshList ();
		m_stack = new Gtk.Stack ();
		m_stack.set_transition_type (Gtk.StackTransitionType.SLIDE_LEFT_RIGHT);
		m_stack.add_child (main_grid);

		this.set_child (m_stack);
		this.autohide = true;
		this.set_parent (widget);
		this.set_position (Gtk.PositionType.BOTTOM);
		this.closed.connect (() => {
			this.unparent ();
		});
		if (widget.get_root () != null) {
			this.popup ();
		}
	}

	public void refreshList () {
		var children = Utils.get_widget_children (main_grid);

		foreach (Gtk.Widget row in children) {
			main_grid.remove (row);
		}

		var list = Share.get_default ().getAccounts ();

		foreach (var account in list) {
			var share_button = new ShareRow (account.getType (), account.getID (), account.getUsername (), account.getIconName ());
			main_grid.append (share_button);
			share_button.clicked.connect (clicked);
		}

		var add_button = new Gtk.Button.with_label (_("Add Accounts...")) {
			has_frame = false
		};

		add_button.clicked.connect (() => {
			SettingsDialog.get_default ().showDialog ("service");
			Logger.debug ("SharePopover: open Settings");
			this.popdown ();
		});

		var separator = new Gtk.Separator (Gtk.Orientation.HORIZONTAL) {
			margin_top = 3,
			margin_bottom = 3
		};

		main_grid.append (separator);

		main_grid.append (add_button);

		// main_grid.add (add_button);
	}

	private void clicked (Gtk.Button row) {
		ShareRow? shareRow = row as ShareRow;

		string id = shareRow.getID ();
		Article? selectedArticle = ColumnView.get_default ().getSelectedArticle ();

		if (selectedArticle != null) {
			var widget = Share.get_default ().shareWidget (shareRow.getType (), selectedArticle.getURL ());
			if (widget == null) {
				shareURL (id, selectedArticle.getURL ());
			} else {
				m_stack.add_child (widget);
				m_stack.set_visible_child (widget);
				widget.share.connect_after ( () => {
					shareURL (id, selectedArticle.getURL ());
				});
				widget.goBack.connect ( () => {
					m_stack.set_visible_child (main_grid);
					m_stack.remove (widget);
				});
			}
		}

	}

	private void shareInternal (string id, string url) {
		Share.get_default ().addBookmark (id, url);
	}

	private void shareURL (string id, string url) {
		this.hide ();
		startShare ();
		shareInternal (id, url);
		string idString =  (id == null || id == "") ? "" : @" to $id";
		Logger.debug (@"bookmark: $url$idString");
		shareDone ();
	}
}

public class FeedReader.ShareForm : Gtk.Box {

	public signal void share ();
	public signal void goBack ();

	public ShareForm () {

	}
}
