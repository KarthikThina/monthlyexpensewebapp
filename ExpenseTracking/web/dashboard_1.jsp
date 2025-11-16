<%@ page import="model.User" %>
<%@ page contentType="text/html;charset=UTF-8" %>

<%
    // Prevent dashboard without login
    User user = (User) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>Dashboard - Expense Tracker</title>

    <!-- Bootstrap -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">

</head>

<body>

    <!-- NAVBAR -->
    <nav class="navbar navbar-expand-lg navbar-dark bg-dark">
        <div class="container">
            <a class="navbar-brand">Expense Tracker</a>

            <div class="ms-auto text-white">
                Welcome, <%= user.getName() %> |
                <a href="LogoutServlet" class="btn btn-outline-light btn-sm">Logout</a>
            </div>
        </div>
    </nav>

    <!-- DASHBOARD CONTENT -->
    <div class="container mt-4">

        <h2 class="mb-4">Dashboard</h2>

        <div class="row">

            <div class="col-md-4">
                <div class="card shadow text-center p-3">
                    <h4>Total Expenses</h4>
                    <h2>₹ 0.00</h2>
                </div>
            </div>

            <div class="col-md-4">
                <div class="card shadow text-center p-3">
                    <h4>This Month</h4>
                    <h2>₹ 0.00</h2>
                </div>
            </div>

            <div class="col-md-4">
                <div class="card shadow text-center p-3">
                    <h4>Categories</h4>
                    <h2>5</h2>
                </div>
            </div>
        </div>

        <div class="mt-4">
            <a href="expenses.jsp" class="btn btn-primary btn-lg">Manage Expenses</a>
        </div>

    </div>

</body>
</html>
