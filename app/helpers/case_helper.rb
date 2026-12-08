module CaseHelper
  # Bootstrap 5 contexts for the status and priority colours.
  CASE_INDICATOR_COLOURS = {
    'new' => 'info', 'open' => 'success',
    'high' => 'warning', 'urgent' => 'danger'
  }.freeze

  def case_status_indicator(status)
    status = status.status if status.class.name == "Case"
    case_indicator(status, CASE_INDICATOR_COLOURS[status] || 'secondary')
  end

  def case_priority_indicator(priority)
    priority = priority.priority if priority.class.name == "Case"

    list_item = ListItem.joins(:list)
                        .where(value: priority)
                        .where("cms_lists.name = ? AND cms_lists.affiliate_id = ?", :ticket_priorities, current_user.affiliate_id)
                        .first

    if list_item.nil?
      case_indicator(priority, CASE_INDICATOR_COLOURS[priority] || 'secondary')
    else
      case_indicator(priority, nil, "background-color: #{list_item.background_color}; color: #{list_item.foreground_color}")
    end
  end

  private

  # Admin pages use Bootstrap 5 badges; the customer portals are still on
  # Bootstrap 3 and keep its labels.
  def case_indicator(text, colour, style = nil)
    if controller_path.start_with?("admin/")
      css = colour ? "badge text-bg-#{colour}" : "badge"
    else
      css = colour ? "label label-#{{ 'secondary' => 'default' }.fetch(colour, colour)}" : "label"
    end
    content_tag(:span, text, class: css, style: style)
  end
end
