//	This file is part of FeedReader.
//
//	FeedReader is free software: you can redistribute it and/or modify
//	it under the terms of the GNU General public License as published by
//	the Free Software Foundation, either version 3 of the License, or
//	(at your option) any later version.
//
//	FeedReader is distributed in the hope that it will be useful,
//	but WITHOUT ANY WARRANTY; without even the implied warranty of
//	MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
//	GNU General public License for more details.
//
//	You should have received a copy of the GNU General public License
//	along with FeedReader.  If not, see <http://www.gnu.org/licenses/>.

public class FeedReader.LoginRow : Gtk.ListBoxRow {

	private BackendInfo m_info;
	private Gtk.Stack m_infoStack;
	private bool m_hovered = false;

	public LoginRow(BackendInfo info)
	{
		m_info = info;

		var icon = new Gtk.Image.from_icon_name(info.iconName);
		icon.margin_start = 10;
		var label = new Gtk.Label(info.name);
		label.set_alignment(0.0f, 0.5f);
		label.get_style_context().add_class("h3");

		var infoIcon = new Gtk.Image.from_icon_name("dialog-information");
		var infoButton = new Gtk.Button();
		infoButton.set_image(infoIcon);
		infoButton.set_relief(Gtk.ReliefStyle.NONE);
		infoButton.set_focus_on_click(false);
		infoButton.valign = Gtk.Align.CENTER;
		infoButton.clicked.connect(infoClicked);

		m_infoStack = new Gtk.Stack();
		m_infoStack.set_transition_type(Gtk.StackTransitionType.CROSSFADE);
		m_infoStack.set_transition_duration(50);
		m_infoStack.valign = Gtk.Align.CENTER;
		m_infoStack.add_named(new Gtk.Label(""), "empty");
		m_infoStack.add_named(infoButton, "button");
		m_infoStack.set_visible_child_name("empty");

		var box = new Gtk.Box(Gtk.Orientation.HORIZONTAL, 15);
		box.margin_top = 2;
		box.margin_bottom = 2;
		box.append(icon);
		label.hexpand = true;
		box.append(label);
		box.append(m_infoStack);
		var box2 = new Gtk.Box(Gtk.Orientation.VERTICAL, 0);
		box2.append(box);
		box2.append(new Gtk.Separator(Gtk.Orientation.HORIZONTAL));

		var motion = new Gtk.EventControllerMotion();
		motion.enter.connect(() => { rowEnter(); });
		motion.leave.connect(() => { rowLeave(); });
		box2.add_controller(motion);

		this.child = box2;
	}

	public BackendInfo getInfo()
	{
		return m_info;
	}

	private void rowEnter()
	{
		m_hovered = true;
		m_infoStack.set_visible_child_name("button");
	}

	private void rowLeave()
	{
		m_hovered = false;
		m_infoStack.set_visible_child_name("empty");
	}

	private void infoClicked()
	{
		var pop = new BackendInfoPopover(m_infoStack, m_info);
		pop.closed.connect_after(() => {
			GLib.Timeout.add(50, () => {
				if(!m_hovered)
				{
					m_infoStack.set_visible_child_name("empty");
				}
				return false;
			});
		});
	}
}
