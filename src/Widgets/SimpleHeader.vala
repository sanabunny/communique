//	This file is part of FeedReader.
//
//	FeedReader is free software: you can redistribute it and/or modify
//	it under the terms of the GNU General Public License as published by
//	the Free Software Foundation, either version 3 of the License, or
//	(at your option) any later version.
//
//	FeedReader is distributed in the hope that it will be useful,
//	but WITHOUT ANY WARRANTY; without even the implied warranty of
//	MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
//	GNU General Public License for more details.
//
//	You should have received a copy of the GNU General Public License
//	along with FeedReader.  If not, see <http://www.gnu.org/licenses/>.

public class FeedReader.SimpleHeader : Gtk.Box {
	private Gtk.HeaderBar m_headerbar;
	private Gtk.Button m_backButton;

	public signal void back ();

	public SimpleHeader () {
		Object (orientation: Gtk.Orientation.HORIZONTAL, spacing: 0);
		m_backButton = new Gtk.Button.with_label (_("Back"));
		m_backButton.get_style_context ().add_class (Granite.STYLE_CLASS_BACK_BUTTON);
		m_backButton.hide ();
		m_backButton.clicked.connect (() => {
			back ();
		});

		var back_grid = new Gtk.Grid () {
			valign = Gtk.Align.CENTER
		};
		back_grid.attach (m_backButton, 0, 0);

		m_headerbar = new Gtk.HeaderBar () {
			hexpand = true,
			show_title_buttons = true
		};
		m_headerbar.pack_start (back_grid);
		this.append (m_headerbar);
		MainWindow.get_default ().set_title ("Communique");
	}

	public void showBackButton (bool show) {
		m_backButton.visible = show;
	}
}
