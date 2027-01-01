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

public class FeedReader.imagePopup : Gtk.Window {

	private Gtk.ScrolledWindow m_scroll;
	private string m_imagePath;
	private Gtk.Image m_image;
	private Gdk.Pixbuf? m_pixbuf = null;
	private double m_currentZoom = 1.0;
	private Gtk.Scale m_scale;
	private Gtk.Revealer m_scaleRevealer;
	private Gtk.Box m_eventBox;
	private Gtk.Overlay m_overlay;
	private Gtk.Revealer m_revealer;
	private Gtk.Button m_saveButton;
	private Gtk.ToggleButton m_zoomButton;
	private double m_dndX;
	private double m_dndY;
	private double m_adjX;
	private double m_adjY;
	private double m_dragBufferX[10];
	private double m_dragBufferY[10];
	private double m_momentumX = 0;
	private double m_momentumY = 0;
	private double m_posX = 0;
	private double m_posY = 0;
	private bool m_hoverHeader = false;
	private bool m_hoverImage = false;
	private bool m_dragWindow = false;
	private bool m_inDrag = false;
	private uint m_OngoingScrollID = 0;
	private double m_maxZoom = 5.0;
	private double m_minZoom = 0.2;
	private double m_initZoom = 1.0;

	public imagePopup(string imagePath, string? url, Gtk.Window parent, double img_height, double img_width)
	{
		this.title = "";
		this.decorated = false;
		this.can_focus = false;
		this.transient_for = parent;
		this.modal = true;
		var win_click = new Gtk.GestureClick ();
		win_click.pressed.connect ((n_press, x, y) => {
			if (!m_hoverImage && !m_hoverHeader) {
				closeWindow ();
			}
		});
		((Gtk.Widget) this).add_controller (win_click);

		m_imagePath = imagePath;

		m_image = new Gtk.Image();
		try
		{
			m_pixbuf = new Gdk.Pixbuf.from_file(m_imagePath);
			m_image.set_from_pixbuf(m_pixbuf);
		}
		catch(GLib.Error e)
		{
			Logger.error(@"imagePopup: failed to load $m_imagePath: $(e.message)");
		}

		m_scale = new Gtk.Scale.with_range(Gtk.Orientation.HORIZONTAL, m_minZoom, m_maxZoom, 0.2);
		m_scale.draw_value = false;
		m_scale.set_size_request(200, 0);
		m_scale.add_mark(1.0, Gtk.PositionType.BOTTOM, null);
		m_scale.value_changed.connect(() => {
			setImageScale(m_scale.get_value());
		});

		m_scaleRevealer = new Gtk.Revealer();
		m_scaleRevealer.valign = Gtk.Align.FILL;
		m_scaleRevealer.set_transition_type(Gtk.RevealerTransitionType.SLIDE_RIGHT);
		m_scaleRevealer.set_child(m_scale);

		var surface = parent.get_surface ();
		var monitor = (surface != null) ? Gdk.Display.get_default ().get_monitor_at_surface (surface) : null;
		Gdk.Rectangle geo = (monitor != null) ? monitor.get_geometry () : Gdk.Rectangle () { width = 1280, height = 800 };
		double win_width  = (int)(geo.width*0.8);
		double win_height = (int)(geo.height*0.8);
		double min_height = 300;
		double min_widht = 500;

		m_scroll = new Gtk.ScrolledWindow ();
		m_scroll.set_child(m_image);


		if(img_width <= win_width)
		{
			if(img_width < min_widht)
			{
				win_width = min_widht;
			}
			else
			{
				win_width = img_width;
			}
		}
		else if(img_width > win_width)
		{
			m_initZoom = win_width/img_width;
			setImageScale(m_initZoom);
		}

		if(img_height * m_initZoom <= win_height)
		{
			if(img_height < min_height)
			{
				win_height = min_height;
			}
			else
			{
				win_height = img_height * m_initZoom;
			}
		}

		m_saveButton = new Gtk.Button.from_icon_name("document-save-symbolic");
		m_saveButton.clicked.connect(() => {
			Utils.saveImageDialog(m_imagePath);
		});

		m_zoomButton = new Gtk.ToggleButton();
		m_zoomButton.set_child(new Gtk.Image.from_icon_name("zoom-in-symbolic"));
		m_zoomButton.toggled.connect(() => {
			if(m_zoomButton.get_active())
			{
				m_scale.set_value(m_currentZoom);
				m_scaleRevealer.set_reveal_child(true);
			}
			else
			{
				setImageScale(m_initZoom);
				m_scaleRevealer.set_reveal_child(false);
			}
		});

		var header = new Gtk.HeaderBar ();
		header.show_title_buttons = true;
		header.set_size_request(0, 30);
		header.get_style_context().add_class("imageOverlay");
		header.get_style_context().add_class("titlebar");
		header.pack_start(m_saveButton);
		header.pack_start(m_zoomButton);
		header.pack_start(m_scaleRevealer);
		var headerEvents = new Gtk.WindowHandle ();
		headerEvents.set_child (header);
		var header_motion = new Gtk.EventControllerMotion ();
		header_motion.enter.connect ((x, y) => {
			m_hoverHeader = true;
			m_dragWindow = false;
		});
		header_motion.leave.connect (() => {
			m_hoverHeader = false;
		});
		headerEvents.add_controller (header_motion);

		if(url != null && url != "")
		{
			var urlButton = new Gtk.Button.with_label("Open URL");
			urlButton.set_tooltip_text(url);
			urlButton.get_style_context().add_class("headerbutton");
			urlButton.clicked.connect(() => {
				try{
					Gtk.show_uri(MainWindow.get_default(), url, Gdk.CURRENT_TIME);
				}
				catch(GLib.Error e) {
					Logger.debug("could not open the link in an external browser: %s".printf(e.message));
				}
			});
			header.pack_start(urlButton);
		}

		m_revealer = new Gtk.Revealer();
		m_revealer.valign = Gtk.Align.START;
		m_revealer.set_transition_type(Gtk.RevealerTransitionType.SLIDE_DOWN);
		m_revealer.set_child(headerEvents);

		m_overlay = new Gtk.Overlay();
		m_overlay.set_child(m_scroll);
		m_overlay.add_overlay(m_revealer);


		m_eventBox = new Gtk.Box (Gtk.Orientation.VERTICAL, 0);
		m_overlay.hexpand = true;
		m_overlay.vexpand = true;
		m_eventBox.append (m_overlay);

		var click_ctrl = new Gtk.GestureClick ();
		click_ctrl.set_button (0);
		click_ctrl.pressed.connect ((n_press, x, y) => {
			eventButtonPressed (click_ctrl.get_current_button (), x, y);
		});
		click_ctrl.released.connect ((n_press, x, y) => {
			eventButtonReleased (click_ctrl.get_current_button ());
		});
		m_eventBox.add_controller (click_ctrl);

		var motion_ctrl = new Gtk.EventControllerMotion ();
		motion_ctrl.enter.connect ((x, y) => {
			onEnter ();
		});
		motion_ctrl.leave.connect (() => {
			onLeave ();
		});
		motion_ctrl.motion.connect ((x, y) => {
			if (m_inDrag) {
				motionNotify (x, y);
			}
		});
		m_eventBox.add_controller (motion_ctrl);

		var key_ctrl = new Gtk.EventControllerKey ();
		key_ctrl.key_pressed.connect (keyPressed);
		((Gtk.Widget) this).add_controller (key_ctrl);

		this.set_child (m_eventBox);
		this.set_size_request((int)win_width, (int)win_height);
	}

	private void setImageScale(double scale)
	{
		if(scale > m_maxZoom)
		{
			scale = m_maxZoom;
		}
		else if(scale < m_minZoom)
		{
			scale = m_minZoom;
		}

		m_currentZoom = scale;
		if(m_pixbuf == null)
		{
			return;
		}

		int width = (int)(m_pixbuf.get_width() * scale);
		int height = (int)(m_pixbuf.get_height() * scale);
		if(width > 0 && height > 0)
		{
			var scaled = m_pixbuf.scale_simple(width, height, Gdk.InterpType.BILINEAR);
			if(scaled != null)
			{
				m_image.set_from_pixbuf(scaled);
			}
		}
	}

	private void motionNotify (double x, double y)
	{
		m_posX = x;
		m_posY = y;
		double diff_x = m_dndX - x;
		double diff_y = m_dndY - y;
		m_scroll.vadjustment.value = m_adjY + diff_y;
		m_scroll.hadjustment.value = m_adjX + diff_x;
	}

	private void eventButtonPressed (uint button, double x, double y)
	{
		if(!m_hoverHeader)
		{
			if(button == MouseButton.MIDDLE)
			{
				if(m_OngoingScrollID > 0)
				{
					GLib.Source.remove(m_OngoingScrollID);
					m_OngoingScrollID = 0;
				}
				m_posX = x;
				m_posY = y;
				for(int i = 0; i < 10; ++i)
				{
					m_dragBufferX[i] = m_posX;
					m_dragBufferY[i] = m_posY;
				}
				m_inDrag = true;
				this.set_cursor_from_name ("move");

				m_dndX = x;
				m_dndY = y;
				m_adjX = m_scroll.hadjustment.value;
				m_adjY = m_scroll.vadjustment.value;
				GLib.Timeout.add(10, updateDragMomentum);
			}
			else if(button == MouseButton.LEFT)
			{
				closeWindow();
			}
		}
	}

	private void eventButtonReleased (uint button)
	{
		if(button == MouseButton.MIDDLE)
		{
			m_posX = 0;
			m_posY = 0;
			m_inDrag = false;
			this.set_cursor (null);
			m_OngoingScrollID = GLib.Timeout.add(20, ScrollDragRelease);
		}
	}


	private bool keyPressed (uint keyval, uint keycode, Gdk.ModifierType state)
	{
		if(keyval == Gdk.Key.Escape)
		{
			closeWindow();
			return true;
		}
		return false;
	}

	private void onEnter ()
	{
		m_hoverImage = true;
		m_revealer.set_reveal_child(true);
		m_revealer.show();
	}

	private void onLeave ()
	{
		if(m_dragWindow)
		{
			return;
		}

		m_hoverImage = false;
		m_revealer.set_reveal_child(false);
	}

	private bool updateDragMomentum()
	{
		if(!m_inDrag)
		{
			return false;
		}

		for(int i = 9; i > 0; --i)
		{
			m_dragBufferX[i] = m_dragBufferX[i-1];
			m_dragBufferY[i] = m_dragBufferY[i-1];
		}

		m_dragBufferX[0] = m_posX;
		m_dragBufferY[0] = m_posY;
		m_momentumX = (m_dragBufferX[9] - m_dragBufferX[0])/2;
		m_momentumY = (m_dragBufferY[9] - m_dragBufferY[0])/2;

		return true;
	}

	private bool ScrollDragRelease()
	{
		if(m_inDrag)
		{
			return true;
		}

		Gtk.Allocation allocation;
		this.get_allocation(out allocation);

		if(m_momentumX != 0)
		{
			m_momentumX /= 1.2;
			double pageWidth = this.get_allocated_width();
			double adjhValue = pageWidth * m_momentumX / allocation.width;
			double oldhAdj = m_scroll.hadjustment.value;
			double upperH = m_scroll.hadjustment.upper;
			if ((oldhAdj + adjhValue) > (upperH - pageWidth)
			|| (oldhAdj + adjhValue) < 0)
			{
				m_momentumX = 0;
			}
			double newXScrollPos = double.min(oldhAdj + adjhValue, upperH - pageWidth);
			m_scroll.hadjustment.value = (int)newXScrollPos;
		}

		if(m_momentumY != 0)
		{
			m_momentumY /= 1.2;
			double pageHeight = this.get_allocated_height();
			double adjvValue = pageHeight * m_momentumY / allocation.height;
			double oldvAdj = m_scroll.vadjustment.value;
			double upperV = m_scroll.vadjustment.upper;
			if ((oldvAdj + adjvValue) > (upperV - pageHeight)
			|| (oldvAdj + adjvValue) < 0)
			{
				m_momentumY = 0;
			}
			double newYScrollPos = double.min(oldvAdj + adjvValue, upperV - pageHeight);
			m_scroll.vadjustment.value = (int)newYScrollPos;
		}

		if((m_momentumX < 1 && m_momentumX > -1) && (m_momentumY < 1 && m_momentumY > -1))
		{
			m_OngoingScrollID = 0;
			return false;
		}
		else
		{
			return true;
		}
	}

	private void closeWindow()
	{
		if(m_OngoingScrollID != 0)
		{
			GLib.Source.remove(m_OngoingScrollID);
			m_OngoingScrollID = 0;
		}
		this.destroy();
	}
}
