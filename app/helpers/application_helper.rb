module ApplicationHelper
  def active_nav?(controller_name)
    current_page?(controller: controller_name) ? "font-bold text-blue-600" : ""
  end
  
  def format_currency(amount, currency = "USD")
    "#{currency} #{number_to_currency(amount, unit: '')}"
  end
  
  def format_date(date)
    date.strftime("%B %d, %Y") if date.is_a?(Date) || date.is_a?(Time)
  end
end
