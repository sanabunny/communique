/*
* SPDX-License-Identifier: GPL-3.0-or-later
* SPDX-FileCopyrightText: 2021 Your Name <singharajdeep97@gmail.com>
*/

public class FeedReader.ServiceInfo : Gtk.Box {
	private Gtk.Overlay m_overlay;
	private Gtk.Stack m_stack;
	private Gtk.Spinner m_spinner;
	private Gtk.Image m_logo;
	private Gtk.Label m_label;
	private Gtk.Label m_offline;
	private Gtk.Box m_box;

	public ServiceInfo () {
		Object (orientation: Gtk.Orientation.VERTICAL, spacing: 0);
		m_logo = new Gtk.Image.from_file ("");
		m_logo.pixel_size = 32;
		m_label = new Gtk.Label ("") {
			halign = Gtk.Align.CENTER,
			margin_start = 10,
			margin_end = 10,
			margin_top = 6
		};
		m_label.set_ellipsize (Pango.EllipsizeMode.END);
		m_label.get_style_context ().add_class (Granite.STYLE_CLASS_H3_LABEL);
		m_label.get_style_context ().add_class ("dim-label");

		m_offline = new Gtk.Label ("OFFLINE") {
			halign = Gtk.Align.CENTER,
			margin_start = 10,
			margin_end = 10,
			margin_top = 4,
			visible = false
		};
		m_offline.get_style_context ().add_class ("osd");

		m_box = new Gtk.Box (Gtk.Orientation.VERTICAL, 0) {
			hexpand = true,
			halign = Gtk.Align.CENTER,
			valign = Gtk.Align.CENTER
		};
		m_box.append (m_logo);
		m_box.append (m_label);
		m_box.append (m_offline);
		m_box.margin_top = 12;
		m_box.margin_bottom = 4;

		m_spinner = new Gtk.Spinner ();

		m_stack = new Gtk.Stack ();
		m_stack.add_named (m_box, "info");
		m_stack.add_named (m_spinner, "spinner");
		m_stack.get_style_context ().add_class ("sidebar");
		m_overlay = new Gtk.Overlay ();
		m_overlay.set_child (m_stack);
		this.append (m_overlay);
	}

	public void refresh () {
		string? service_icon = FeedReaderBackend.get_default ().symbolicIcon ();
		string? user_name = FeedReaderBackend.get_default ().accountName ();
		string? server = FeedReaderBackend.get_default ().getServerURL ();

		if (this.is_visible ()) {
			if (user_name == "none" || service_icon == "none") {
				m_spinner.start ();
				m_stack.set_visible_child_name ("spinner");
			}
			else {
				m_logo.set_from_icon_name (service_icon);
				m_label.set_label (user_name);
				m_stack.set_visible_child_name ("info");
				if (server != "none") {
					this.set_tooltip_text (Utils.shortenURL (server));
				}
			}
		}

	}

	public void setOffline () {
		m_offline.visible = true;
	}

	public void setOnline () {
		m_offline.visible = false;
	}
}
