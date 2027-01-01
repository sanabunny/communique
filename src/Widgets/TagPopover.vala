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

public class FeedReader.TagPopover : Gtk.Popover {

	private Gtk.ListBox m_list;
	private Gtk.Box m_box;
	private Gtk.Viewport m_viewport;
	private Gtk.Entry m_entry;
	private Gtk.Stack m_stack;
	private Gee.List<Tag> m_tags;
	private Gtk.EntryCompletion m_complete;
	private Gee.List<Tag> m_availableTags;

	public TagPopover(Gtk.Widget widget)
	{
		m_availableTags = new Gee.ArrayList<Tag>();
		m_tags = new Gee.ArrayList<Tag>();
		Article? selectedArticle = ColumnView.get_default().getSelectedArticle();
		var db = DataBase.readOnly();
		if(selectedArticle != null)
		{
			Gee.List<string> tagIDs = selectedArticle.getTagIDs();
			foreach(string tagID in tagIDs)
			{
				var tag = db.read_tag(tagID);
				// FIXME: Sometimes articles claim to have tags that don't exist
				// in the DB. This works around that but we should fix the
				// underlying problem at some point
				if (tag != null)
				{
					m_tags.add(tag);
				}
			}
		}

		m_stack = new Gtk.Stack();
		m_stack.set_transition_type(Gtk.StackTransitionType.NONE);
		m_stack.set_transition_duration(0);

		var empty_label = new Gtk.Label(_("Add Tag:"));
		empty_label.get_style_context().add_class("h4");
		empty_label.xalign = 0;
		empty_label.yalign = 0.5f;
		m_stack.add_named(empty_label, "empty");

		m_list = new Gtk.ListBox();
		Utils.set_widget_margin (m_list, 2);
		m_list.set_size_request(150, 0);
		m_list.set_selection_mode(Gtk.SelectionMode.NONE);
		m_box = new Gtk.Box(Gtk.Orientation.VERTICAL, 0);
		Utils.set_widget_margin (m_box, 10);

		var tag_label = new Gtk.Label(_("Tags:"));
		tag_label.get_style_context().add_class("h4");
		tag_label.xalign = 0;
		tag_label.yalign = 0.5f;
		m_viewport = new Gtk.Viewport(null, null);
		m_viewport.get_style_context().add_class("servicebox");
		m_viewport.set_child (m_list);
		m_viewport.margin_bottom = 10;
		var box = new Gtk.Box(Gtk.Orientation.VERTICAL, 0);
		box.append (tag_label);
		box.append (m_viewport);
		m_stack.add_named(box, "tags");


		setupEntry();
		populateList();


		m_box.append (m_stack);
		m_box.append (m_entry);

		this.set_child (m_box);
		this.set_parent (widget);
		this.set_position (Gtk.PositionType.BOTTOM);
		this.closed.connect (() => {
			this.unparent ();
		});
		if (widget.get_root () != null) {
			this.popup ();
		}

		if(m_tags.size == 0)
		{
			m_stack.set_visible_child_name("empty");
		}
		else
		{
			m_stack.set_visible_child_name("tags");
		}
	}


	private void populateList()
	{
		foreach(Tag t in m_tags)
		{
			var row = new TagPopoverRow(t);
			row.remove_tag.connect(removeTag);
			m_list.append(row);
		}
	}

	private void prepareCompletion()
	{
		m_complete = new Gtk.EntryCompletion();
		m_entry.set_completion(m_complete);

		Gtk.ListStore list_store = new Gtk.ListStore(1, typeof (string));
		m_complete.set_model(list_store);
		m_complete.set_text_column(0);
		Gtk.TreeIter iter;

		var tags = DataBase.readOnly().read_tags();

		foreach(Tag tag in tags)
		{
			bool alreadyHasTag = false;

			foreach(Tag tag2 in m_tags)
			{
				if(tag2.getTitle() == tag.getTitle())
				{
					alreadyHasTag = true;
				}
			}

			if(!alreadyHasTag)
			{
				list_store.append(out iter);
				list_store.set(iter, 0, tag.getTitle());
				m_availableTags.add(tag);
			}
		}
	}

	private void setupEntry()
	{
		m_entry = new Gtk.Entry();
		m_entry.margin_top = 0;
		m_entry.set_placeholder_text(_("add Tag"));
		m_entry.set_icon_from_icon_name(Gtk.EntryIconPosition.SECONDARY, "edit-clear-symbolic");
		m_entry.icon_press.connect((pos) => {
			if(pos == Gtk.EntryIconPosition.SECONDARY)
			{
				m_entry.set_text("");
			}
		});
		m_entry.activate.connect(() => {
			unowned string str = m_entry.get_text();
			if(str == "")
			{
				return;
			}
			bool available = false;
			Tag? selectedTag = null;

			foreach(Tag tag in m_tags)
			{
				if(str == tag.getTitle())
				{
					Logger.debug("TagPopover: article already tagged");
					m_entry.set_text("");
					return;
				}
			}

			foreach(Tag tag in m_availableTags)
			{
				if(str == tag.getTitle())
				{
					Logger.debug("TagPopover: tag available");
					selectedTag = tag;
					available = true;
					break;
				}
			}

			if(!available)
			{
				selectedTag = FeedReaderBackend.get_default().createTag(str);
				Logger.debug("TagPopover: %s created with id %s".printf(str, selectedTag.getTagID()));
			}
			FeedReaderBackend.get_default().tagArticle(getActiveArticleID(), selectedTag, true);


			var row = new TagPopoverRow(selectedTag);
			row.remove_tag.connect(removeTag);
			m_list.append(row);
			m_stack.set_visible_child_name("tags");
			m_entry.set_text("");
		});

		prepareCompletion();
	}

	private void removeTag(TagPopoverRow row)
	{
		FeedReaderBackend.get_default().tagArticle(getActiveArticleID(), row.getTag(), false);
		m_list.remove(row);

		foreach(Tag tag in m_tags)
		{
			if(tag.getTagID() == row.getTagID())
			{
				m_tags.remove(tag);
				break;
			}
		}

		if(Utils.get_widget_children (m_list).length() == 0)
		{
			m_stack.set_visible_child_name("empty");
		}

		ColumnView.get_default().removeTagFromSelectedRow(row.getTagID());
	}

	private Article getActiveArticleID()
	{
		return ColumnView.get_default().getSelectedArticle();
	}

	public bool entryFocused()
	{
		return m_entry.has_focus;
	}

}
