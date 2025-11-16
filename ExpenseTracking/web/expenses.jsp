<%@ page import="java.sql.*" %>
<%
Integer userId = (Integer) session.getAttribute("userId");
if (userId == null) {
    response.sendRedirect("login.html");
    return;
}
%>

<!DOCTYPE html>
<html>
<head>
    <title>Expenses</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
</head>

<body class="bg-light">
    
    <!-- NAVBAR -->
    <nav class="navbar navbar-expand-lg navbar-dark bg-primary">
        <div class="container">
            <a class="navbar-brand" href="index.html">Expense Tracker</a>
            <h6 class="text-white ms-3">Welcome User ID: <%= userId %></h6>

            <div class="collapse navbar-collapse">
                <ul class="navbar-nav ms-auto">
                    <li class="nav-item"><a class="nav-link active" href="dashboard.jsp">Dashboard</a></li>
                    <li class="nav-item"><a class="nav-link" href="expenses.jsp">Expense</a></li>
                    <li class="nav-item"><a class="nav-link" href="addexpense.jsp">Add Expense</a></li>
                    <li class="nav-item"><a class="nav-link" href="login.html">Logout</a></li>
                </ul>
            </div>
        </div>
    </nav>

<div class="container mt-4">
    <h3>All Expenses 
        <a href="addexpense.jsp" class="btn btn-primary btn-sm float-end">+ Add Expense</a>
    </h3>

    <table class="table table-bordered table-striped mt-3 bg-white">
        <thead class="table-dark">
            <tr>
                <th>Date</th>
                <th>Category</th>
                <th>Subcategory</th>
                <th>Amount</th>
                <th>Note</th>
                <th>Actions</th>
            </tr>
        </thead>

        <tbody>
        <%
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection con = DriverManager.getConnection(
                "jdbc:mysql://localhost:3306/expense_db", "root", "pass@123"
            );

            PreparedStatement ps = con.prepareStatement(
                "SELECT e.id, e.expense_date, c.category_name, sc.subcategory_name, e.amount, e.note " +
                "FROM expenses e " +
                "LEFT JOIN categories c ON e.category_id = c.id " +
                "LEFT JOIN sub_categories sc ON e.subcategory_id = sc.id " +
                "WHERE e.user_id = ? ORDER BY e.expense_date DESC, e.id DESC"
            );

            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();

            boolean found = false;
            while (rs.next()) {
                found = true;
        %>

        <tr>
            <td><%= rs.getString("expense_date") %></td>
            <td><%= rs.getString("category_name") %></td>
            <td><%= rs.getString("subcategory_name") == null ? "-" : rs.getString("subcategory_name") %></td>
            <td>&#8377; <%= rs.getDouble("amount") %></td>
            <td><%= rs.getString("note") %></td>
            <td>
                <a href="editexpense.jsp?id=<%=rs.getInt("id")%>" class="btn btn-warning btn-sm">Edit</a>
                <a href="deleteexpense.jsp?id=<%=rs.getInt("id")%>" class="btn btn-danger btn-sm"
                   onclick="return confirm('Delete expense?');">Delete</a>
            </td>
        </tr>

        <%
            }
            if (!found) {
                out.println("<tr><td colspan='6' class='text-center text-muted'>No expenses found</td></tr>");
            }

            con.close();
        } catch (Exception e) {
            out.println("<tr><td colspan='6'>Error: " + e.getMessage() + "</td></tr>");
        }
        %>
        </tbody>
    </table>
</div>

</body>
</html>
