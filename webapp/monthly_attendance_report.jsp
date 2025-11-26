<%@ page language="java" contentType="text/html; charset=ISO-8859-1" pageEncoding="ISO-8859-1"%>
<%@ page import="com.om.attendance.*"%>
<%@ page import="java.sql.*"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Student Attendance System</title>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <link rel="stylesheet" type="text/css" href="css/bootstrap.css" />
    <link rel="stylesheet" type="text/css" href="css/jquery.dataTables.css" />
    <script src="https://ajax.googleapis.com/ajax/libs/jquery/3.3.1/jquery.min.js"></script>
    <script src="https://maxcdn.bootstrapcdn.com/bootstrap/4.1.3/js/bootstrap.min.js"></script>
</head>
<body style="background-color: #F0F0F0";>
    <%
        if (session.getAttribute("uname") != null && session.getAttribute("uname") != "") {
    %>
    <jsp:include page="admin_side_header.jsp"></jsp:include>
    <div class="container-fluid">
        <div class="panel panel-default shadow p-3 mb-5">
            <div class="panel-body">
                <div class="alert alert-info shadow p-3 mb-5" style="text-transform: uppercase">
                    Attendance Reports / Monthly Attendance Report
                </div>
                <div class="panel panel shadow p-3 mb-5">
                    <div class="panel-heading bg-light" style="text-transform: uppercase; font-size: small; font-weight: bold;">
                        Monthly Attendance Report&nbsp;&nbsp;&nbsp;[&nbsp;<%=(new java.util.Date()).toLocaleString()%>&nbsp;]&nbsp;&nbsp;
                    </div>
                    <div class="panel-body">
                        <form action="monthly_attendance_report.jsp" method="post">
                            <div class="form-row">
                                <div class="form-group col-md-4">
                                    <input type="date" class="form-control" id="sdate" name="sdate">
                                </div>
                                <div class="form-group">
                                    <label><b>To</b></label>
                                </div>
                                <div class="form-group col-md-4">
                                    <input type="date" class="form-control" id="edate" name="edate">
                                </div>
                                <div class="form-group col-md-2">
                                    <input type="submit" class="btn btn-primary" value="Search">
                                </div>
                            </div>
                        </form>

                        <table id="table" class="table table-bordered">
                            <thead>
                                <tr>
                                    <th>Student Id</th>
                                    <th>Student Name</th>
                                    <th>Total Present Days</th>
                                    <th>Total Absent Days</th>
                                </tr>
                            </thead>
                            <tbody>
                                <%
                                    boolean found = false;
                                    String sdate = request.getParameter("sdate");
                                    String edate = request.getParameter("edate");

                                    // Validate the dates
                                    if (sdate == null || sdate.isEmpty() || edate == null || edate.isEmpty()) {
                                        out.println("<tr><td colspan='4'>Please select both start and end dates.</td></tr>");
                                    } else {
                                        try {
                                            Connection con = DatabaseConnection.getConnection();
                                            Statement st = con.createStatement();
                                            ResultSet rs = st.executeQuery("SELECT student_attendance.student_id, students.stud_name, " +
                                                "COUNT(CASE WHEN attendance = 'present' THEN 1 END) AS Present_Count, " +
                                                "COUNT(CASE WHEN attendance = 'absent' THEN 1 END) AS Absent_Count, " +
                                                "COUNT(DISTINCT system_date) AS Total_Count " +
                                                "FROM student_attendance, students " +
                                                "WHERE student_attendance.student_id = students.student_id " +
                                                "AND system_date BETWEEN '" + sdate + "' AND '" + edate + "' " +
                                                "GROUP BY student_id");

                                            while (rs.next()) {
                                                found = true;
                                                int id = rs.getInt(1);
                                                String student_name = rs.getString(2);
                                                int toadys_present = rs.getInt(3);
                                                int todays_absent = rs.getInt(4);
                                %>
                                <tr>
                                    <td><%= id %></td>
                                    <td><%= student_name %></td>
                                    <td><label style='color: #00ff00;'><%= toadys_present %></label></td>
                                    <td><label style='color: #ff0000;'><%= todays_absent %></label></td>
                                </tr>
                                <%
                                            }
                                            if (!found) {
                                %>
                                <tr>
                                    <td colspan="4">No attendance found between the selected dates.</td>
                                </tr>
                                <%
                                            }
                                        } catch (SQLException e) {
                                            out.println("<tr><td colspan='4'>Error while fetching data: " + e.getMessage() + "</td></tr>");
                                        }
                                    }
                                %>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>
    </div>
    <%
        } else {
            response.sendRedirect("index.jsp");
        }
    %>
</body>
<script src="js/jquery-3.1.1.js"></script>
<script src="js/bootstrap.js"></script>
<script src="js/script.js"></script>
<script src="js/jquery.dataTables.min.js"></script>
<script type="text/javascript">
    $(document).ready(function() {
        $('#table').DataTable();
    });
</script>
</html>
