module ApplicationHelper
  # Una fila que lleva a un formulario: para quien no puede editar se muestra igual, pero sin link.
  def editable_row(path, editable: can_edit?, **options, &block)
    editable ? link_to(path, options, &block) : content_tag(:div, options, &block)
  end

  def pesos(amount, sign: false)
    amount = amount.to_d
    precision = (amount % 1).zero? ? 0 : 2
    formatted = number_to_currency(amount.abs, unit: "$", format: "%u %n", delimiter: ".", separator: ",", precision: precision)
    prefix = amount.negative? ? "−" : (sign && amount.positive? ? "+" : "")
    "#{prefix}#{formatted}"
  end

  def qty(value)
    value = value.to_d
    number_with_precision(value, precision: (value % 1).zero? ? 0 : 2, delimiter: ".", separator: ",")
  end

  def fecha(date, format = :corta)
    return "" if date.blank?
    case format
    when :corta then l(date, format: "%-d %b")
    when :larga then l(date, format: "%A %-d de %B")
    else l(date, format: format)
    end
  end

  def relative_day(date)
    today = Date.current
    case date
    when today then "Hoy"
    when today + 1 then "Mañana"
    when today - 1 then "Ayer"
    else fecha(date, :larga).capitalize
    end
  end

  # Enlaces a Google Maps armados sólo con números o texto codificado.
  def client_map_url(client)
    query =
      if client.located?
        "#{client.latitude.to_f},#{client.longitude.to_f}"
      elsif client.address.present?
        ERB::Util.url_encode([ client.address, client.zone, "Uruguay" ].compact_blank.join(", "))
      end
    "https://www.google.com/maps/search/?api=1&query=#{query}" if query
  end

  def client_directions_url(client)
    return unless client.located?
    "https://www.google.com/maps/dir/?api=1&destination=#{client.latitude.to_f},#{client.longitude.to_f}"
  end

  def stock_amount(product, quantity = product.stock_quantity)
    "#{qty(quantity)} #{product.unit_short}"
  end

  def stock_badge(product)
    label = { "agotado" => (product.stock_quantity.negative? ? "Negativo" : "Sin stock"), "bajo" => "Stock bajo", "ok" => "En stock" }[product.stock_status]
    tag.span(label, class: "badge badge--stock-#{product.stock_status}")
  end

  def status_badge(order)
    tag.span(order.status_label, class: "badge badge--#{order.status}")
  end

  def nav_item(label, path, icon, active, desktop_only: false)
    link_to path, class: [ "tabbar__item", ("is-active" if active), ("tabbar__item--desktop" if desktop_only) ], aria: { current: (active ? "page" : nil) } do
      safe_join([ icon(icon), tag.span(label) ])
    end
  end

  def icon(name, size: 22)
    paths = ICONS.fetch(name)
    tag.svg(paths.html_safe, viewBox: "0 0 24 24", width: size, height: size, fill: "none", stroke: "currentColor",
            "stroke-width": 1.8, "stroke-linecap": "round", "stroke-linejoin": "round", class: "icon", aria: { hidden: true })
  end

  def page_header(title, back: nil, &block)
    render "shared/page_header", title: title, back: back, actions: (capture(&block) if block)
  end

  ICONS = {
    home: '<path d="M3 11.5 12 4l9 7.5"/><path d="M5 10v10h14V10"/><path d="M10 20v-6h4v6"/>',
    orders: '<path d="M6 3h12l1 4H5z"/><path d="M5 7v13h14V7"/><path d="M9 11h6M9 15h4"/>',
    clients: '<circle cx="9" cy="8" r="3.5"/><path d="M2.5 20c.8-3.6 3.4-5.5 6.5-5.5s5.7 1.9 6.5 5.5"/><path d="M16 4.5a3.5 3.5 0 0 1 0 7"/><path d="M18 14.8c2 .7 3.2 2.5 3.6 5.2"/>',
    products: '<path d="M4 14c0-5 3.6-9 8-9s8 4 8 9"/><path d="M3 14h18v3a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/><path d="M9 9.5c.5-1 1.6-1.8 3-1.8"/>',
    payments: '<rect x="2.5" y="6" width="19" height="12" rx="2"/><circle cx="12" cy="12" r="2.6"/><path d="M6 9.5v5M18 9.5v5"/>',
    more: '<circle cx="5" cy="12" r="1.4"/><circle cx="12" cy="12" r="1.4"/><circle cx="19" cy="12" r="1.4"/>',
    plus: '<path d="M12 5v14M5 12h14"/>',
    back: '<path d="M15 5l-7 7 7 7"/>',
    chevron: '<path d="M9 5l7 7-7 7"/>',
    phone: '<path d="M5 4h3l2 5-2.5 1.5a11 11 0 0 0 6 6L15 14l5 2v3a2 2 0 0 1-2 2A16 16 0 0 1 3 6a2 2 0 0 1 2-2"/>',
    whatsapp: '<path d="M4 20l1.3-3.9A8 8 0 1 1 8 19z"/><path d="M9 9.5c0 3 2.5 5.5 5.5 5.5l1-1.5-2-1-1 .8a4 4 0 0 1-2-2l.8-1-1-2z"/>',
    map: '<path d="M12 21s-6.5-5.6-6.5-11a6.5 6.5 0 0 1 13 0c0 5.4-6.5 11-6.5 11z"/><circle cx="12" cy="10" r="2.3"/>',
    edit: '<path d="M4 20h4L19 9l-4-4L4 16z"/><path d="M13.5 6.5l4 4"/>',
    check: '<path d="M5 12.5l4.5 4.5L19 7"/>',
    search: '<circle cx="11" cy="11" r="6.5"/><path d="M16 16l4.5 4.5"/>',
    share: '<circle cx="18" cy="5.5" r="2.5"/><circle cx="6" cy="12" r="2.5"/><circle cx="18" cy="18.5" r="2.5"/><path d="M8.2 10.8l7.6-4.1M8.2 13.2l7.6 4.1"/>',
    quote: '<path d="M7 3h7l4 4v14H7z"/><path d="M14 3v4h4"/><path d="M10 12h5M10 16h5"/><path d="M4 7v14"/>',
    calendar: '<rect x="3.5" y="5" width="17" height="15" rx="2"/><path d="M3.5 10h17M8 3v4M16 3v4"/>',
    print: '<path d="M7 9V3h10v6"/><rect x="3" y="9" width="18" height="8" rx="2"/><path d="M7 14h10v7H7z"/>',
    users: '<circle cx="12" cy="8" r="4"/><path d="M4 21c1-4 4-6 8-6s7 2 8 6"/>',
    logout: '<path d="M15 4h4v16h-4"/><path d="M10 8l-4 4 4 4M6 12h10"/>',
    alert: '<path d="M12 4 2.5 20h19z"/><path d="M12 10v4.5M12 17.5v.01"/>',
    trash: '<path d="M4 7h16M9 7V4h6v3M6 7l1 13h10l1-13"/>',
    minus: '<path d="M5 12h14"/>',
    box: '<path d="M3.5 7.5 12 3l8.5 4.5v9L12 21l-8.5-4.5z"/><path d="M3.5 7.5 12 12l8.5-4.5M12 12v9"/>',
    chart: '<path d="M4 20V10M10 20V4M16 20v-7M22 20H2"/>',
    truck: '<path d="M3 6h11v10H3zM14 10h4l3 3v3h-7"/><circle cx="7" cy="17.5" r="1.8"/><circle cx="17" cy="17.5" r="1.8"/>'
  }.freeze
end
