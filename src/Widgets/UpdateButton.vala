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

public class FeedReader.UpdateButton : Gtk.Button {

	private Gtk.Image m_icon;
	private Gtk.Spinner m_spinner;
	private bool m_status;
	private Gtk.Stack m_stack;
	private Gtk.Label m_ProgressText;
	private bool m_hasPopup;
	private bool m_isCancellable;
	private Gtk.Popover m_Popover;
	private string m_tooltip;

	public UpdateButton.from_icon_name(string iconname, string tooltip, string shortcut, bool progressPopup = false, bool cancellable = false)
	{
		m_icon = new Gtk.Image.from_icon_name(iconname) {
			tooltip_markup = Granite.markup_accel_tooltip ({shortcut}, tooltip)
		};
		setup(cancellable, progressPopup);
	}

	public UpdateButton.from_resource(string iconname, string tooltip, bool progressPopup = false, bool cancellable = false)
	{
		m_icon = new Gtk.Image.from_resource(iconname);
		setup(cancellable, progressPopup);
	}

	private void setup(bool progressPopup, bool cancellable)
	{
		m_hasPopup = progressPopup;
		m_isCancellable = cancellable;
		m_spinner = new Gtk.Spinner();
		m_spinner.set_size_request(16,16);

		m_stack = new Gtk.Stack();
		m_stack.set_transition_duration(100);
		m_stack.set_transition_type(Gtk.StackTransitionType.CROSSFADE);
		m_stack.add_named(m_spinner, "spinner");
		m_stack.add_named(m_icon, "icon");

		if(m_hasPopup)
		{
			m_ProgressText = new Gtk.Label(Settings.state().get_string("sync-status"));
			m_ProgressText.margin_top = 20;
			m_ProgressText.margin_bottom = 20;
			m_ProgressText.margin_start = 20;
			m_ProgressText.margin_end = 20;
			m_Popover = new Gtk.Popover();
			m_Popover.set_parent(this);
			m_Popover.child = m_ProgressText;
			var click = new Gtk.GestureClick();
			click.button = 3;
			click.pressed.connect(() => { onClick(); });
			this.add_controller(click);
		}

		this.child = m_stack;
		this.has_frame = false;
		this.focus_on_click = false;
	}

	public void updating(bool status, bool insensitive = true)
	{
		Logger.debug("UpdateButton: update status");
		m_status = status;
		this.set_has_tooltip(!status);
		if(insensitive)
		{
			this.setSensitive(!status);
		}
		if(status)
		{
			this.set_tooltip_text(_("Cancel"));
			m_stack.set_visible_child_name("spinner");
			m_spinner.start();
		}
		else
		{
			this.set_tooltip_text(m_tooltip);
			m_stack.set_visible_child_name("icon");
			m_spinner.stop();
		}
	}

	public bool getStatus()
	{
		return m_status;
	}

	public void setSensitive(bool sensitive)
	{
		// FIXME: dont set sensitive if canceling
		Logger.debug("UpdateButton: setSensitive %s".printf(sensitive ? "true" : "false"));
		this.sensitive = sensitive;
	}

	public void setProgress(string text)
	{
		if(m_hasPopup)
		{
			m_ProgressText.set_text(text);
		}
	}

	private void onClick()
	{
		if(m_status && !m_Popover.get_visible())
		{
			m_Popover.popup();
		}
	}

	public void setIcon(Gtk.Image icon)
	{
		m_icon = icon;
	}

}
