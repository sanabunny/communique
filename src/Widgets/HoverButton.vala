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

public class FeedReader.HoverButton : Gtk.Box {

	private Gtk.Button m_button;
	private Gtk.Stack m_stack;
	private Gtk.Image m_inactive;
	private Gtk.Image m_active;
	private bool m_isActive;
	public signal void clicked (bool active);

	private string m_shortcut;
	private string m_tooltip_text;
	private string m_alt_tooltip_text;

	public HoverButton (Gtk.Image inactive, Gtk.Image active, bool isActive, string shortcut, string tooltip_text, string alt_tooltip_text) {
		m_inactive = inactive;
		m_active = active;
		m_isActive = isActive;
		m_shortcut = shortcut;
		m_tooltip_text = tooltip_text;
		m_alt_tooltip_text = alt_tooltip_text;

		m_stack = new Gtk.Stack ();
		m_button = new Gtk.Button ();
		m_button.has_frame = false;
		m_button.focus_on_click = false;
		m_button.clicked.connect (() => {
			toggle ();
			clicked (m_isActive);
		});

		m_stack.add_named (inactive, "inactive");
		m_stack.add_named (active, "active");
		m_button.child = m_stack;

		if (isActive) {
			m_stack.set_visible_child_name ("active");
		}
		else {
			m_stack.set_visible_child_name ("inactive");
		}

		this.append (m_button);

		var motion = new Gtk.EventControllerMotion ();
		motion.enter.connect (() => { onEnter (); });
		motion.leave.connect (() => { onLeave (); });
		this.add_controller (motion);
	}

	private void setActiveIcon () {
		m_stack.set_visible_child_name ("active");
		m_button.tooltip_markup = Granite.markup_accel_tooltip  ({m_shortcut}, m_tooltip_text);
		m_active.show ();
	}

	private void setInactiveIcon () {
		m_stack.set_visible_child_name ("inactive");
		m_button.tooltip_markup = Granite.markup_accel_tooltip  ({m_shortcut}, m_alt_tooltip_text);
		m_inactive.show ();
	}

	public void toggle () {
		setActive (!m_isActive);
	}

	public void setActive (bool active) {
		m_isActive = active;

		if (m_isActive) {
			setActiveIcon ();
		}
		else if (!m_isActive) {
			setInactiveIcon ();
		}
	}


	private void onEnter () {
		if (m_isActive) {
			setInactiveIcon ();
		}
		else {
			setActiveIcon ();
		}
	}

	private void onLeave () {
		if (m_isActive) {
			setActiveIcon ();
		}
		else {
			setInactiveIcon ();
		}
	}
}
