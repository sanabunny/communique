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

public class FeedReader.ColorPopover : Gtk.Popover {
	private Gtk.Grid m_grid;
	public signal void newColorSelected (int color);


	public ColorPopover (Gtk.Widget widget) {
		m_grid = new Gtk.Grid ();
		m_grid.set_column_spacing (5);
		m_grid.set_row_spacing (5);
		m_grid.set_column_homogeneous (true);
		m_grid.set_row_homogeneous (true);
		m_grid.set_halign (Gtk.Align.CENTER);
		m_grid.set_valign (Gtk.Align.CENTER);
		Utils.set_widget_margin (m_grid, 5);
		int columns = 4;
		int rows = Constants.COLORS.length/4;
		int color = 0;
		ColorCircle tmpCircle;

		for (int i = 0; i < rows; ++i) {
			for (int j = 0; j < columns; ++j) {
				tmpCircle = new ColorCircle (color);
				tmpCircle.clicked.connect ( (color) => {
					newColorSelected (color);
					this.hide ();
				});
				m_grid.attach (tmpCircle, j, i, 1, 1);
				++color;
			}
		}

		this.set_child (m_grid);
		this.autohide = true;
		this.set_parent (widget);
		this.popup ();
		this.set_position (Gtk.PositionType.BOTTOM);
	}
}
