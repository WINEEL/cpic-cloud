<%
    String type = Html.param(request, "type");
    String pageTitle, unit, sql;
    switch (type) {
        case "attacks" -> {
            pageTitle = "Attack Rank (attacks per file)";
            unit = "attacks";
            sql = "SELECT CONCAT(file_name, ' (', COALESCE(owner, '?'), ')') AS label, COUNT(*) AS value FROM attacks GROUP BY file_name, owner ORDER BY value DESC, label";
        }
        case "time" -> {
            pageTitle = "Upload Time Delay";
            unit = "ms";
            sql = "SELECT CONCAT(file_name, ' (', owner, ')') AS label, ROUND(time_ms, 2) AS value FROM upload_metrics ORDER BY created_at, id";
        }
        case "throughput" -> {
            pageTitle = "Upload Throughput";
            unit = "KB/s";
            sql = "SELECT CONCAT(file_name, ' (', owner, ')') AS label, ROUND(throughput_kbps, 1) AS value FROM upload_metrics ORDER BY created_at, id";
        }
        default -> {
            type = "downloads";
            pageTitle = "Download Rank (downloads per file)";
            unit = "downloads";
            sql = "SELECT CONCAT(file_name, ' (', owner, ')') AS label, download_count AS value FROM cloud_files ORDER BY download_count DESC, label";
        }
    }
    List<Map<String, Object>> rows = Db.query(sql);
    double max = 0;
    for (Map<String, Object> r : rows) max = Math.max(max, ((Number) r.get("value")).doubleValue());
%>
<%@ include file="/WEB-INF/jspf/top.jspf" %>

<% if (rows.isEmpty()) { %>
  <p class="card">No data yet.</p>
<% } else { %>
  <div class="card chart" role="img" aria-label="<%= Html.h(pageTitle) %>">
    <% for (Map<String, Object> r : rows) {
         double v = ((Number) r.get("value")).doubleValue();
         double pct = max > 0 ? v * 100 / max : 0; %>
      <div class="bar-row">
        <span class="bar-label" title="<%= Html.h(r.get("label")) %>"><%= Html.h(r.get("label")) %></span>
        <span class="bar-track"><span class="bar" style="width: <%= String.format(java.util.Locale.ROOT, "%.1f", pct) %>%"></span></span>
        <span class="bar-value"><%= r.get("value") %> <small><%= unit %></small></span>
      </div>
    <% } %>
  </div>
<% } %>

<%@ include file="/WEB-INF/jspf/bottom.jspf" %>
