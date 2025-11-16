<%@ page import="java.sql.*" %>

<%
Integer userId = (Integer) session.getAttribute("userId");
if (userId == null) {
    response.sendRedirect("login.html");
    return;
}

int expenseId = Integer.parseInt(request.getParameter("id"));
String date="", note="";
double amount=0;
int categoryId=0, subCategoryId=0;

Class.forName("com.mysql.cj.jdbc.Driver");
Connection con = DriverManager.getConnection(
    "jdbc:mysql://localhost:3306/expense_db","root","pass@123"
);

PreparedStatement ps = con.prepareStatement(
    "SELECT * FROM expenses WHERE id=? AND user_id=?"
);
ps.setInt(1, expenseId);
ps.setInt(2, userId);
ResultSet rs = ps.executeQuery();

if (rs.next()) {
    date = rs.getString("expense_date");
    amount = rs.getDouble("amount");
    note = rs.getString("note");
    categoryId = rs.getInt("category_id");
    subCategoryId = rs.getInt("subcategory_id");
}
%>

<!DOCTYPE html>
<html>
<head>
<title>Edit Expense</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">

<script>
function loadSub() {
    let cat = document.getElementById("category_id").value;
    let xhr = new XMLHttpRequest();
    xhr.open("GET", "load_subcategories.jsp?category_id=" + cat, true);

    xhr.onload = function() {
        document.getElementById("subcategory_id").innerHTML = this.responseText;
    }
    xhr.send();
}
</script>
</head>

<body>

<div class="container mt-4">
<h2>Edit Expense</h2>

<form action="updateexpense.jsp" method="post">
    <input type="hidden" name="id" value="<%=expenseId%>">

    <label>Date</label>
    <input type="date" name="date" class="form-control" value="<%=date%>" required>

    <label class="mt-3">Category</label>
    <select name="category_id" id="category_id" class="form-select" onchange="loadSub()" required>
        <%
        ps = con.prepareStatement("SELECT * FROM categories");
        rs = ps.executeQuery();
        while (rs.next()) {
        %>
            <option value="<%=rs.getInt("id")%>"
                <%= (rs.getInt("id") == categoryId) ? "selected" : "" %>>
                <%= rs.getString("category_name") %>
            </option>
        <% } %>
    </select>

    <label class="mt-3">Subcategory</label>
    <select name="subcategory_id" id="subcategory_id" class="form-select">
        <option value="">-- Select Subcategory --</option>

        <%
        ps = con.prepareStatement("SELECT * FROM sub_categories WHERE category_id=?");
        ps.setInt(1, categoryId);
        rs = ps.executeQuery();

        while (rs.next()) {
        %>
            <option value="<%=rs.getInt("id")%>"
                <%= (rs.getInt("id") == subCategoryId) ? "selected" : "" %>>
                <%= rs.getString("subcategory_name") %>
            </option>
        <% } %>
    </select>

    <label class="mt-3">Amount</label>
    <input type="number" name="amount" class="form-control" value="<%=amount%>" step="0.01" required>

    <label class="mt-3">Note</label>
    <textarea name="note" class="form-control"><%=note%></textarea>

    <button class="btn btn-primary mt-3">Update</button>
    <a href="expenses.jsp" class="btn btn-secondary mt-3">Cancel</a>
</form>
</div>

</body>
</html>
