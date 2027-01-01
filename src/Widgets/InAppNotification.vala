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

public class FeedReader.InAppNotification : Gtk.Revealer {

	private Gtk.Box m_box;
	private Gtk.Button m_Button;
	private uint m_timeout_id = 0;
	public signal void action();
	public signal void dismissed();

	public InAppNotification(string message, string buttonText, string? tooltip = null, int timeout = 5)
	{
		m_Button = new Gtk.Button.with_label(buttonText);
		setup(message, tooltip, timeout);
	}

	public InAppNotification.withIcon(string message, string icon, string? tooltip = null, int timeout = 5)
	{
		m_Button = new Gtk.Button.from_icon_name(icon, Gtk.IconSize.BUTTON);
		setup(message, tooltip, timeout);
	}

	public InAppNotification.withIcon_from_resource(string message, string icon, string? tooltip = null, int timeout = 5)
	{
		m_Button = new Gtk.Button();
		m_Button.set_image(new Gtk.Image.from_resource(icon));
		setup(message, tooltip, timeout);
	}

	public void dismiss()
	{
		if(m_timeout_id > 0)
		{
			GLib.Source.remove(m_timeout_id);
			m_timeout_id = 0;
		}
		this.reveal_child = false;
		dismissed();
		this.destroy();
	}

	private void setup(string message, string? tooltip, int timeout)
	{
		var close_button = new Gtk.Button.from_icon_name ("window-close-symbolic", Gtk.IconSize.MENU);
		close_button.get_style_context ().add_class ("close-button");
		close_button.clicked.connect (() => {
			dismiss ();
		});
		m_Button.set_tooltip_text(tooltip);
		m_box = new Gtk.Box(Gtk.Orientation.HORIZONTAL, 10);
		m_box.get_style_context().add_class("app-notification");
		m_box.pack_start (close_button);
		m_box.pack_start(new Gtk.Label(message));
		m_box.pack_start(m_Button);

		this.valign = Gtk.Align.START;
		this.halign = Gtk.Align.CENTER;
		this.transition_type = Gtk.RevealerTransitionType.SLIDE_DOWN;
		this.reveal_child = true;
		this.add(m_box);

		if(timeout > 0)
		{
			m_timeout_id = GLib.Timeout.add_seconds(timeout, () => {
				m_timeout_id = 0;
				dismiss();
				return false;
			});
		}

		m_Button.clicked.connect(() => {
			action();
		});
	}
}
