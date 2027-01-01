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

public class FeedReader.fullscreenButton : Gtk.Box {

	private Gtk.Revealer m_revealer;
	private Gtk.Button m_button;
	public signal void click();

	public fullscreenButton(string iconName, Gtk.Align align)
	{
		Object (orientation: Gtk.Orientation.VERTICAL, spacing: 0);
		this.valign = Gtk.Align.CENTER;
		this.halign = align;
		this.hide();

		m_button = new Gtk.Button.from_icon_name(iconName);
		m_button.clicked.connect(() => {
			click();
		});
		Utils.set_widget_margin (m_button, 20);

		m_revealer = new Gtk.Revealer();
		m_revealer.get_style_context().add_class("osd");
		Utils.set_widget_margin (m_revealer, 40);
		m_revealer.set_transition_type(Gtk.RevealerTransitionType.CROSSFADE);
		m_revealer.set_transition_duration(300);
		m_revealer.set_child(m_button);
		this.append(m_revealer);
	}

	public void reveal(bool show)
	{
		if(show)
		{
			this.visible = true;
			m_button.show();
			m_revealer.set_reveal_child(true);
		}
		else
		{
			m_revealer.set_reveal_child(false);
			this.visible = false;
		}
	}

}
