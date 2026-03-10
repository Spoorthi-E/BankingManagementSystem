package com.bank.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.bank.util.DBConnection;

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String ipAddress = request.getRemoteAddr();

        Connection conn = null;
        PreparedStatement stmt = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();

            String sql = "SELECT * FROM users WHERE username = ? AND password = ? AND is_active = true";
            stmt = conn.prepareStatement(sql);
            stmt.setString(1, username);
            stmt.setString(2, password);

            rs = stmt.executeQuery();

            if (rs.next()) {
                // User found - get data first
                int userId = rs.getInt("user_id");
                String dbUsername = rs.getString("username");
                String role = rs.getString("role");
                
                // Create session
                HttpSession session = request.getSession();
                session.setAttribute("userId", userId);
                session.setAttribute("username", dbUsername);
                session.setAttribute("role", role);
                
                // Log successful login
                logLoginAttempt(conn, username, ipAddress, true, null);
                
                // Redirect based on role
                if ("ADMIN".equals(role)) {
                    response.sendRedirect("admin-dashboard.jsp");
                } else {
                    response.sendRedirect("dashboard.jsp");
                }
            } else {
                // Check if user exists but wrong password
                String checkUserSql = "SELECT username FROM users WHERE username = ?";
                PreparedStatement checkStmt = conn.prepareStatement(checkUserSql);
                checkStmt.setString(1, username);
                ResultSet checkRs = checkStmt.executeQuery();
                
                String failureReason;
                if (checkRs.next()) {
                    failureReason = "Invalid password";
                } else {
                    failureReason = "User not found";
                }
                
                checkRs.close();
                checkStmt.close();
                
                // Log failed login
                logLoginAttempt(conn, username, ipAddress, false, failureReason);
                
                response.sendRedirect("login.jsp?error=true");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("login.jsp?error=true");
        } finally {
            try {
                if (rs != null) rs.close();
                if (stmt != null) stmt.close();
                if (conn != null) conn.close();
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }

    private void logLoginAttempt(Connection conn, String username, String ipAddress, boolean success, String failureReason) {
        try {
            String logSql = "INSERT INTO login_attempts (username, ip_address, success, failure_reason) VALUES (?, ?, ?, ?)";
            PreparedStatement logStmt = conn.prepareStatement(logSql);
            logStmt.setString(1, username);
            logStmt.setString(2, ipAddress);
            logStmt.setBoolean(3, success);
            logStmt.setString(4, failureReason);
            logStmt.executeUpdate();
            logStmt.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}