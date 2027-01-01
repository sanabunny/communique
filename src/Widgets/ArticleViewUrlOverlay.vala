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

public class FeedReader.ArticleViewUrlOverlay : Gtk.Box {

	private Gtk.Revealer m_revealer;
	private Gtk.Label m_label;

	public ArticleViewUrlOverlay ()
	{
		Object (orientation: Gtk.Orientation.VERTICAL, spacing: 0);
		m_label = new Gtk.Label (null) {
			margin_start = 6,
			margin_end = 6
		};
		m_label.height_request = 25;

		var grid = new Gtk.Grid ();
		grid.get_style_context ().add_class ("overlay-bar");
		grid.attach (m_label, 0, 0);

		m_revealer = new Gtk.Revealer ();
		m_revealer.set_transition_type (Gtk.RevealerTransitionType.CROSSFADE);
		m_revealer.set_child (grid);

		this.valign = Gtk.Align.END;
		Utils.set_widget_margin (this, 6);
		this.append (m_revealer);
	}

	public void setURL (string uri, Gtk.Align align) {
		int length = 45;
		string url = uri;
		if (url.length >= length)
		{
			url = url.substring (0, length-3) + "...";
		}
		m_label.label = url;
		this.halign = Gtk.Align.END;
	}

	public void reveal (bool show) {
		if (show)
		{
			this.visible = true;
			m_label.show ();
		}

		m_revealer.set_reveal_child (show);
	}
}
