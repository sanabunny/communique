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

public class FeedReader.ColorCircle : Gtk.DrawingArea {

	private int m_color;
	private bool m_hovered = false;
	public signal void clicked(int color);

	public ColorCircle(int color, bool clickable = true)
	{
		m_color = color;
		set_content_width(16);
		set_content_height(16);
		set_draw_func(drawIcon);

		if(clickable)
		{
			var motion = new Gtk.EventControllerMotion();
			motion.enter.connect(() => {
				m_hovered = true;
				queue_draw();
			});
			motion.leave.connect(() => {
				m_hovered = false;
				queue_draw();
			});
			add_controller(motion);

			var click = new Gtk.GestureClick();
			click.button = 1;
			click.pressed.connect((n_press, x, y) => {
				if(n_press == 1)
				{
					Logger.debug("ColorCircle: click");
					clicked(m_color);
				}
			});
			add_controller(click);
		}
	}

	public void newColor(int color)
	{
		m_color = color;
		queue_draw();
	}

	private void drawIcon(Gtk.DrawingArea area, Cairo.Context context, int width, int height)
	{
		var color = Gdk.RGBA();
		color.parse(Constants.COLORS[m_color]);
		double lighten = m_hovered ? 0.7 : 1.0;

		context.set_line_width(2);
		context.set_fill_rule(Cairo.FillRule.EVEN_ODD);

		double half = double.min(width, height) / 2.0;
		context.set_source_rgba(color.red, color.green, color.blue, 0.6 * lighten);
		context.arc(half, half, half, 0, 2 * Math.PI);
		context.fill_preserve();

		context.arc(half, half, half - (half / 4.0), 0, 2 * Math.PI);
		context.set_source_rgba(color.red, color.green, color.blue, 0.6 * lighten);
		context.fill();
	}
}
