<%@ page import="java.sql.*" %>
<%@ page contentType="text/html;charset=UTF-8" %>

<%
    // Check login session
    if (session.getAttribute("userId") == null) {
        response.sendRedirect("index.html");
        return;
    }

    int userId = (Integer) session.getAttribute("userId");

    // ---------------------------
    // Handle selected month (YYYY-MM)
    // ---------------------------
    String selectedMonth = request.getParameter("month");

    if (selectedMonth == null) {
        java.time.LocalDate today = java.time.LocalDate.now();
        selectedMonth = today.getYear() + "-" + String.format("%02d", today.getMonthValue());
    }

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    double totalExpense = 0;
    double totalIncome = 0;
    double balance = 0;

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        con = DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/expense_db",
            "root",
            "pass@123"
        );

        /* -----------------------------
            MONTHLY EXPENSE FROM expenses TABLE
            (Corrected)
           ----------------------------- */

        ps = con.prepareStatement(
            "SELECT SUM(amount) AS totalExpense " +
            "FROM expenses " +
            "WHERE user_id=? " +
            "AND DATE_FORMAT(expense_date, '%Y-%m')=?"
        );
        ps.setInt(1, userId);
        ps.setString(2, selectedMonth);
        rs = ps.executeQuery();

        if (rs.next()) totalExpense = rs.getDouble("totalExpense");
        rs.close(); ps.close();

        /* -----------------------------
           MONTHLY INCOME FROM monthly_summary
           ----------------------------- */
        ps = con.prepareStatement(
            "SELECT SUM(total_income) AS totalIncome " +
            "FROM monthly_summary WHERE user_id=? AND month_year=?"
        );
        ps.setInt(1, userId);
        ps.setString(2, selectedMonth);
        rs = ps.executeQuery();

        if (rs.next()) totalIncome = rs.getDouble("totalIncome");
        rs.close(); ps.close();

        balance = totalIncome - totalExpense;

    } catch (Exception e) {
        out.println("Error: " + e.getMessage());
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Dashboard | Expense Tracker</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
</head>

<body style="background:#f4f6fa;">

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

        <h2 class="mb-4">Dashboard</h2>

        <!-- MONTH SELECTOR -->
        <form method="get" class="mb-4">
            <label><strong>Select Month</strong></label>
            <input type="month" name="month" value="<%=selectedMonth%>" class="form-control" style="max-width:240px;">
            <button class="btn btn-primary mt-2">Load</button>
        </form>

        <!-- SUMMARY CARDS -->
        <div class="row">
            <div class="col-md-4">
                <div class="card p-3 shadow">
                    <h5>Monthly Expense</h5>
                    <h3>₹ <%= totalExpense %></h3>
                </div>
            </div>

            <div class="col-md-4">
                <div class="card p-3 shadow">
                    <h5>Monthly Income</h5>
                    <h3>₹ <%= totalIncome %></h3>
                </div>
            </div>

            <div class="col-md-4">
                <div class="card p-3 shadow">
                    <h5>Balance</h5>
                    <h3>₹ <%= balance %></h3>
                </div>
            </div>
        </div>

        <hr class="my-4">

        <!-- RECENT EXPENSES TABLE -->
        <h4>Recent Expenses</h4>

        <table class="table table-striped table-bordered mt-3">
            <thead class="table-dark">
                <tr>
                    <th>Date</th>
                    <th>Category</th>
                    <th>Subcategory</th>
                    <th>Amount</th>
                    <th>Note</th>
                </tr>
            </thead>
            <tbody>
                <%
                    try {
                        ps = con.prepareStatement(
                            "SELECT e.expense_date, c.category_name, sc.subcategory_name, " +
                            "e.amount, e.note " +
                            "FROM expenses e " +
                            "LEFT JOIN categories c ON e.category_id = c.id " +
                            "LEFT JOIN sub_categories sc ON e.subcategory_id = sc.id " +
                            "WHERE e.user_id=? " +
                            "ORDER BY e.expense_date DESC LIMIT 20"
                        );

                        ps.setInt(1, userId);
                        rs = ps.executeQuery();

                        while (rs.next()) {
                %>

                <tr>
                    <td><%= rs.getString("expense_date") %></td>
                    <td><%= rs.getString("category_name") %></td>
                    <td><%= rs.getString("subcategory_name") != null ? rs.getString("subcategory_name") : "-" %></td>
                    <td>₹ <%= rs.getDouble("amount") %></td>
                    <td><%= rs.getString("note") %></td>
                </tr>

                <% 
                        }
                    } catch (Exception e) {
                        out.println("<tr><td colspan='5'>Error loading expenses</td></tr>");
                    }
                %>
            </tbody>
        </table>
    </div>
</body>
</html>
