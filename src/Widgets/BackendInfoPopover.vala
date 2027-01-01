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

public class FeedReader.BackendInfoPopover : Gtk.Popover {

	private BackendInfo m_info;

	public BackendInfoPopover(Gtk.Widget widget, BackendInfo info)
	{
		m_info = info;

		int space = 25;

		var typeLabel = new Gtk.Label("Type:");
		typeLabel.hexpand = true;
		typeLabel.get_style_context().add_class("h3");
		typeLabel.xalign = 0.0f;
		typeLabel.yalign = 0.5f;


		var licenseLabel = new Gtk.Label("License:");
		licenseLabel.hexpand = true;
		licenseLabel.get_style_context().add_class("h3");
		licenseLabel.xalign = 0.0f;
		licenseLabel.yalign = 0.5f;


		var priceLabel = new Gtk.Label("Price:");
		priceLabel.hexpand = true;
		priceLabel.get_style_context().add_class("h3");
		priceLabel.xalign = 0.0f;
		priceLabel.yalign = 0.5f;


		var grid = new Gtk.Grid();
		grid.set_column_spacing(20);
		grid.set_row_spacing(5);
		Utils.set_widget_margin (grid, 10);
		grid.attach(typeLabel, 0, 0, 1, 1);
		grid.attach(licenseLabel, 0, 1, 1, 1);
		grid.attach(priceLabel, 0, 2, 1, 1);



		if(BackendFlags.LOCAL in m_info.flags)
		{
			var icon = getIcon("feed-local-symbolic", "Local Files only");
			grid.attach(icon, 1, 0, 1, 1);
		}
		else
		{
			if(BackendFlags.HOSTED in m_info.flags)
			{
				var icon = getIcon("feed-cloud-symbolic", "Synced with Service");
				grid.attach(icon, 1, 0, 1, 1);
			}
			else if(BackendFlags.SELF_HOSTED in m_info.flags)
			{
				var box = new Gtk.Box(Gtk.Orientation.HORIZONTAL, 5);
				box.append (getIcon("feed-cloud-symbolic", "Synced with Service"));
				box.append (getIcon("feed-server-symbolic", "Self-hosted Service"));
				grid.attach(box, 1, 0, 1, 1);
				space = 50;
			}
		}


		if(BackendFlags.FREE_SOFTWARE in m_info.flags)
		{
			var icon = getIcon("feed-gpl-symbolic", "Free Software");
			grid.attach(icon, 1, 1, 1, 1);
		}
		else if(BackendFlags.PROPRIETARY in m_info.flags)
		{
			var icon = getIcon("feed-copyright-symbolic", "Proprietary Software");
			grid.attach(icon, 1, 1, 1, 1);
		}

		if(BackendFlags.FREE in m_info.flags)
		{
			var icon = getIcon("feed-free-symbolic", "Free Service");
			grid.attach(icon, 1, 2, 1, 1);
		}
		else if(BackendFlags.PAID in m_info.flags)
		{
			var icon = getIcon("feed-nonfree-symbolic", "Paid Service");
			grid.attach(icon, 1, 2, 1, 1);
		}
		else if(BackendFlags.PAID_PREMIUM in m_info.flags)
		{
			var icon = getIcon("feed-nonfree-symbolic", "Free basic usage with paid Premium");
			grid.attach(icon, 1, 2, 1, 1);
		}


		var nameLabel = new Gtk.Label(m_info.name);
		nameLabel.get_style_context().add_class("h2");
		nameLabel.xalign = 0.0f;
		nameLabel.yalign = 0.5f;

		var eventbox = new Gtk.Box(Gtk.Orientation.HORIZONTAL, 0);
		var web_click = new Gtk.GestureClick();
		web_click.pressed.connect((n_press, x, y) => { websiteClicked(); });
		eventbox.add_controller(web_click);
		eventbox.append(getIcon("feed-website-symbolic", m_info.website));
		var nameBox = new Gtk.Box(Gtk.Orientation.HORIZONTAL, space);
		nameBox.append (nameLabel);
		nameBox.append (eventbox);
		Utils.set_widget_margin (nameBox, 10);
		nameBox.margin_bottom = 5;

		var separator = new Gtk.Separator(Gtk.Orientation.HORIZONTAL);

		var box = new Gtk.Box(Gtk.Orientation.VERTICAL, 0);
		box.append(nameBox);
		box.append(separator);
		grid.vexpand = true;
		box.append(grid);


		this.child = box;
		this.set_parent(widget);
		this.set_position(Gtk.PositionType.BOTTOM);

		eventbox.set_cursor_from_name("pointer");
	}

	private void websiteClicked()
	{
		Gtk.show_uri(MainWindow.get_default(), m_info.website, Gdk.CURRENT_TIME);
	}

	private Gtk.Image getIcon(string name, string tooltip)
	{
		var icon = new Gtk.Image.from_icon_name(name);
		icon.halign = Gtk.Align.END;
		icon.set_tooltip_text(tooltip);
		return icon;
	}


}
