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

public class FeedReader.ServiceSettingsPopover : Gtk.Popover {

	public signal void newAccount(string type);


	public ServiceSettingsPopover(Gtk.Widget widget)
	{
		var list = new Gtk.ListBox();
		Utils.set_widget_margin (list, 10);
		list.set_selection_mode(Gtk.SelectionMode.BROWSE);
		list.row_activated.connect((row) => {
			newAccount(((ServiceSettingsPopoverRow)row).getType());
			this.hide();
		});

		foreach(var account in Share.get_default().getAccountTypes())
		{
			var row = new ServiceSettingsPopoverRow(account.getAccountName(), account.getType(), account.getIconName());
			list.append(row);
		}

		this.set_child (list);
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

}


public class FeedReader.ServiceSettingsPopoverRow : Gtk.ListBoxRow {

	private string m_name;
	private Gtk.Label m_label;
	private Gtk.Box m_box;
	private string m_type;

	public ServiceSettingsPopoverRow(string serviceName, string type, string iconName)
	{
		m_type = type;
		m_name = serviceName;
		m_box = new Gtk.Box(Gtk.Orientation.HORIZONTAL, 3);
		Utils.set_widget_margin (m_box, 3);

		var icon = new Gtk.Image.from_icon_name(iconName);

		m_label = new Gtk.Label(serviceName);
		m_label.set_wrap_mode(Pango.WrapMode.WORD);
		m_label.set_ellipsize(Pango.EllipsizeMode.END);
		m_label.xalign = 0.5f;
		m_label.yalign = 0.5f;
		m_label.set_justify(Gtk.Justification.LEFT);
		m_label.set_halign(Gtk.Align.START);

		m_box.append (icon);
		m_box.append (m_label);

		this.set_child (m_box);
	}

	public string getType()
	{
		return m_type;
	}

	public string getName()
	{
		return m_name;
	}

}
