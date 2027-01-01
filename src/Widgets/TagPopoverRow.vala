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

public class FeedReader.TagPopoverRow : Gtk.ListBoxRow {

	private Gtk.Revealer m_revealer;
	private Gtk.Box m_box;
	private Tag m_tag;
	private Gtk.Image m_clear;
	public signal void remove_tag(TagPopoverRow row);

	public TagPopoverRow(Tag tag)
	{
		m_tag = tag;
		m_box = new Gtk.Box(Gtk.Orientation.HORIZONTAL, 0);
		var circle = new ColorCircle(tag.getColor(), false);
		circle.margin_start = 2;
		circle.margin_end = 3;
		var label = new Gtk.Label(tag.getTitle());
		label.xalign = 0;
		label.yalign = 0.5f;
		label.hexpand = true;
		m_clear = new Gtk.Image.from_icon_name("edit-clear-symbolic");
		m_clear.margin_end = 5;
		m_clear.opacity = 0.7;

		var motion = new Gtk.EventControllerMotion();
		motion.enter.connect(() => { onEnter(); });
		motion.leave.connect(() => { onLeave(); });
		m_clear.add_controller(motion);

		var click = new Gtk.GestureClick();
		click.pressed.connect(() => { onClick(); });
		m_clear.add_controller(click);

		m_box.append(circle);
		m_box.append(label);
		m_box.append(m_clear);

		m_revealer = new Gtk.Revealer();
		m_revealer.set_transition_type(Gtk.RevealerTransitionType.SLIDE_DOWN);
		m_revealer.set_transition_duration(150);
		m_revealer.child = m_box;
		m_revealer.set_reveal_child(true);

		this.child = m_revealer;
		this.margin_top = 1;
		this.margin_bottom = 1;
	}

	private bool onEnter()
	{
		m_clear.opacity = 1.0;
		return false;
	}

	private bool onLeave()
	{
		m_clear.opacity = 0.7;
		return false;
	}

	private bool onClick()
	{
		m_revealer.set_reveal_child(false);
		remove_tag(this);
		return false;
	}

	public string getTagID()
	{
		return m_tag.getTagID();
	}

	public Tag getTag()
	{
		return m_tag;
	}
}
