module DashboardHelper
  def sidebar_link(label, path, icon, section)
    active = request.path.start_with?("/dashboard/#{section}") ||
             (section == "overview" && request.path == "/dashboard")
    css = active ? "bg-gray-800 text-white" : "text-gray-300 hover:bg-gray-700 hover:text-white"
    link_to path, class: "flex items-center gap-3 px-4 py-2.5 rounded-lg text-sm font-medium #{css}" do
      content_tag(:span, icon, class: "text-lg") + content_tag(:span, label)
    end
  end

  def status_badge(status)
    colors = {
      "completed" => "bg-green-100 text-green-800",
      "running" => "bg-yellow-100 text-yellow-800",
      "failed" => "bg-red-100 text-red-800"
    }
    css = colors[status.to_s] || "bg-gray-100 text-gray-800"
    content_tag(:span, status&.capitalize, class: "inline-flex px-2.5 py-0.5 text-xs font-semibold rounded-full #{css}")
  end

  def score_badge(score)
    css = if score.to_i >= 70
      "bg-green-100 text-green-800"
    elsif score.to_i >= 50
      "bg-yellow-100 text-yellow-800"
    else
      "bg-orange-100 text-orange-800"
    end
    content_tag(:span, "#{score}%", class: "inline-flex px-2.5 py-0.5 text-xs font-semibold rounded-full #{css}")
  end

  def connector_badge(type)
    colors = {
      "lever" => "bg-purple-100 text-purple-800",
      "greenhouse" => "bg-green-100 text-green-800",
      "linkedin" => "bg-blue-100 text-blue-800"
    }
    css = colors[type.to_s] || "bg-gray-100 text-gray-800"
    content_tag(:span, type&.capitalize, class: "inline-flex px-2.5 py-0.5 text-xs font-semibold rounded-full #{css}")
  end

  def active_badge(active)
    if active
      content_tag(:span, "Active", class: "inline-flex px-2.5 py-0.5 text-xs font-semibold rounded-full bg-green-100 text-green-800")
    else
      content_tag(:span, "Inactive", class: "inline-flex px-2.5 py-0.5 text-xs font-semibold rounded-full bg-gray-100 text-gray-500")
    end
  end

  def time_ago_short(iso_string)
    return "N/A" unless iso_string.present?
    time = Time.parse(iso_string.to_s) rescue nil
    return "N/A" unless time
    time_ago_in_words(time) + " ago"
  end
end
