package com.bank.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.Random;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.bank.util.DBConnection;

@WebServlet("/WithdrawServlet")
public class WithdrawServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final double MINIMUM_BALANCE = 500.0;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        Integer userId = (Integer) session.getAttribute("userId");
        
        // Check if user is logged in
        if (userId == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        
        int accountId = Integer.parseInt(request.getParameter("accountId"));
        double amount = Double.parseDouble(request.getParameter("amount"));
        String description = request.getParameter("description");
        
        // Validate minimum withdrawal
        if (amount < 100) {
            response.sendRedirect("withdraw.jsp?error=amount");
            return;
        }
        
        // Set default description if empty
        if (description == null || description.trim().isEmpty()) {
            description = "Cash withdrawal";
        }
        
        Connection conn = null;
        PreparedStatement accountStmt = null;
        PreparedStatement transactionStmt = null;
        ResultSet rs = null;
        
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false); // Start transaction
            
            // Get current balance and verify account belongs to user
            String checkSql = "SELECT balance FROM accounts WHERE account_id = ? AND user_id = ? AND status = 'ACTIVE'";
            accountStmt = conn.prepareStatement(checkSql);
            accountStmt.setInt(1, accountId);
            accountStmt.setInt(2, userId);
            rs = accountStmt.executeQuery();
            
            if (!rs.next()) {
                conn.rollback();
                response.sendRedirect("withdraw.jsp?error=invalid");
                return;
            }
            
            double currentBalance = rs.getDouble("balance");
            
            // Check if sufficient balance
            if (currentBalance < amount) {
                conn.rollback();
                response.sendRedirect("withdraw.jsp?error=insufficient");
                return;
            }
            
            double newBalance = currentBalance - amount;
            
            // Check if minimum balance will be maintained
            if (newBalance < MINIMUM_BALANCE) {
                conn.rollback();
                response.sendRedirect("withdraw.jsp?error=minbalance");
                return;
            }
            
            rs.close();
            accountStmt.close();
            
            // Update account balance
            String updateSql = "UPDATE accounts SET balance = ? WHERE account_id = ?";
            accountStmt = conn.prepareStatement(updateSql);
            accountStmt.setDouble(1, newBalance);
            accountStmt.setInt(2, accountId);
            accountStmt.executeUpdate();
            accountStmt.close();
            
            // Record transaction
            String transactionSql = "INSERT INTO transactions (account_id, transaction_type, amount, balance_after, description, reference_number) VALUES (?, 'WITHDRAWAL', ?, ?, ?, ?)";
            transactionStmt = conn.prepareStatement(transactionSql);
            transactionStmt.setInt(1, accountId);
            transactionStmt.setDouble(2, amount);
            transactionStmt.setDouble(3, newBalance);
            transactionStmt.setString(4, description);
            transactionStmt.setString(5, generateReferenceNumber());
            
            transactionStmt.executeUpdate();
            
            conn.commit(); // Commit transaction
            
            // Redirect with success
            response.sendRedirect("withdraw.jsp?success=true");
            
        } catch (Exception e) {
            try {
                if (conn != null) {
                    conn.rollback();
                }
            } catch (Exception ex) {
                ex.printStackTrace();
            }
            e.printStackTrace();
            response.sendRedirect("withdraw.jsp?error=true");
        } finally {
            try {
                if (rs != null) rs.close();
                if (accountStmt != null) accountStmt.close();
                if (transactionStmt != null) transactionStmt.close();
                if (conn != null) {
                    conn.setAutoCommit(true);
                    conn.close();
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }
    
    // Generate unique transaction reference number
    private String generateReferenceNumber() {
        return "TXN" + System.currentTimeMillis() + new Random().nextInt(1000);
    }
}