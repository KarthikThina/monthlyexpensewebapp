<%@ page contentType="text/html" import="java.sql.*" %>

<%
Integer userId = (Integer) session.getAttribute("userId");
if (userId == null) {
    response.sendRedirect("login.html");
    return;
}

String save = request.getParameter("save");

if (save != null) {
    String expense_date = request.getParameter("expense_date");
    String category_id = request.getParameter("category_id");
    String subcategory_id = request.getParameter("subcategory_id");
    String amount = request.getParameter("amount");
    String note = request.getParameter("note");

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection con = DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/expense_db", "root", "pass@123"
        );

        PreparedStatement ps = con.prepareStatement(
            "INSERT INTO expenses (user_id, category_id, subcategory_id, amount, expense_date, note, created_at) VALUES (?, ?, ?, ?, ?, ?, NOW())"
        );

        ps.setInt(1, userId);
        ps.setInt(2, Integer.parseInt(category_id));

        if (subcategory_id == null || subcategory_id.equals("")) {
            ps.setNull(3, java.sql.Types.INTEGER);
        } else {
            ps.setInt(3, Integer.parseInt(subcategory_id));
        }

        ps.setBigDecimal(4, new java.math.BigDecimal(amount));
        ps.setDate(5, java.sql.Date.valueOf(expense_date));
        ps.setString(6, note);

        ps.executeUpdate();
        con.close();

        response.sendRedirect("expenses.jsp");
        return;

    } catch (Exception e) {
        out.println("Error: " + e.getMessage());
    }
}
%>

<!DOCTYPE html>
<html>
<head>
    <title>Add Expense</title>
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

<body class="bg-light">
<div class="container mt-5">
    <div class="card p-4 shadow">
        <h3>Add New Expense</h3>

        <form action="addexpense.jsp" method="post">
            <input type="hidden" name="save" value="1">

            <label>Date</label>
            <input type="date" name="expense_date" class="form-control mb-3" required>

            <label>Category</label>
            <select name="category_id" id="category_id" class="form-select mb-3" required onchange="loadSub()">
                <option value="">-- Select Category --</option>

                <%
                Class.forName("com.mysql.cj.jdbc.Driver");
                Connection con = DriverManager.getConnection(
                    "jdbc:mysql://localhost:3306/expense_db", "root", "pass@123"
                );
                PreparedStatement ps = con.prepareStatement("SELECT * FROM categories ORDER BY category_name");
                ResultSet rs = ps.executeQuery();
                while (rs.next()) {
                %>
                    <option value="<%=rs.getInt("id")%>"><%=rs.getString("category_name")%></option>
                <% } con.close(); %>
            </select>

            <label>Subcategory</label>
            <select name="subcategory_id" id="subcategory_id" class="form-select mb-3">
                <option value="">-- Select Subcategory --</option>
            </select>

            <label>Amount</label>
            <input type="number" name="amount" class="form-control mb-3" step="0.01" required>

            <label>Note</label>
            <textarea name="note" class="form-control mb-3"></textarea>

            <button class="btn btn-primary w-100">Add Expense</button>
        </form>

        <a href="expenses.jsp" class="mt-3 d-block">Back</a>
    </div>
</div>
</body>
</html>
