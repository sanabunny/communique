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

public class FeedReader.ArticleViewLoadProgress : Gtk.Box {

	private Gtk.Revealer m_revealer;
	private Gtk.ProgressBar m_progress;
	private uint m_timeout_source_id = 0;

	public ArticleViewLoadProgress()
	{
		Object (orientation: Gtk.Orientation.VERTICAL, spacing: 0);
		m_progress = new Gtk.ProgressBar();
		m_progress.set_show_text(false);
		m_revealer = new Gtk.Revealer();
		m_revealer.set_transition_type(Gtk.RevealerTransitionType.SLIDE_DOWN);
		m_revealer.set_transition_duration(100);
		m_revealer.set_child(m_progress);
		this.valign = Gtk.Align.START;
		this.hide();
		this.append(m_revealer);
	}

	public void setPercentage(uint percentage)
	{
		m_progress.set_fraction(percentage);
	}

	public void setPercentageF(double percentage)
	{
		m_progress.set_fraction(percentage);
	}

	public void reveal(bool show)
	{
		if(m_timeout_source_id > 0)
		{
			GLib.Source.remove(m_timeout_source_id);
			m_timeout_source_id = 0;
		}

		if(show)
		{
			this.visible = true;
			m_progress.show();
			m_timeout_source_id = Timeout.add(300, () => {
				m_revealer.set_reveal_child(true);
				m_timeout_source_id = 0;
				return false;
			});
		}
		else
		{
			m_revealer.set_reveal_child(false);
		}
	}

	public void reset()
	{
		reveal(false);
	}


}
