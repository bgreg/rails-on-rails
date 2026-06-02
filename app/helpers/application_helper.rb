module ApplicationHelper
  def render_markdown(text)
    return "" if text.blank?

    Commonmarker.to_html(text, options: { render: { hardbreaks: false } }).html_safe
  end

  def citation_parts(citation)
    repo, rest = citation.split(" ", 2)
    { repo: repo, rest: rest }
  end
end
