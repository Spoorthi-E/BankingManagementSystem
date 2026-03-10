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

@WebServlet("/TransferServlet")
public class TransferServlet extends HttpServlet {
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
        
        int fromAccountId = Integer.parseInt(request.getParameter("fromAccountId"));
        String toAccountNumber = request.getParameter("toAccountNumber");
        double amount = Double.parseDouble(request.getParameter("amount"));
        String description = request.getParameter("description");
        
        // Validate minimum transfer
        if (amount < 100) {
            response.sendRedirect("transfer.jsp?error=amount");
            return;
        }
        
        // Set default description if empty
        if (description == null || description.trim().isEmpty()) {
            description = "Fund transfer";
        }
        
        Connection conn = null;
        PreparedStatement stmt = null;
        ResultSet rs = null;
        
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false); // Start transaction
            
            // 1. Get sender account details and verify ownership
            String fromAccountSql = "SELECT account_number, balance FROM accounts WHERE account_id = ? AND user_id = ? AND status = 'ACTIVE'";
            stmt = conn.prepareStatement(fromAccountSql);
            stmt.setInt(1, fromAccountId);
            stmt.setInt(2, userId);
            rs = stmt.executeQuery();
            
            if (!rs.next()) {
                conn.rollback();
                response.sendRedirect("transfer.jsp?error=invalid");
                return;
            }
            
            String fromAccountNumber = rs.getString("account_number");
            double fromBalance = rs.getDouble("balance");
            rs.close();
            stmt.close();
            
            // Check if trying to transfer to same account
            if (fromAccountNumber.equals(toAccountNumber)) {
                conn.rollback();
                response.sendRedirect("transfer.jsp?error=self");
                return;
            }
            
            // 2. Check if sender has sufficient balance
            if (fromBalance < amount) {
                conn.rollback();
                response.sendRedirect("transfer.jsp?error=insufficient");
                return;
            }
            
            double newFromBalance = fromBalance - amount;
            
            // 3. Check if minimum balance will be maintained
            if (newFromBalance < MINIMUM_BALANCE) {
                conn.rollback();
                response.sendRedirect("transfer.jsp?error=minbalance");
                return;
            }
            
            // 4. Get recipient account details
            String toAccountSql = "SELECT account_id, balance FROM accounts WHERE account_number = ? AND status = 'ACTIVE'";
            stmt = conn.prepareStatement(toAccountSql);
            stmt.setString(1, toAccountNumber);
            rs = stmt.executeQuery();
            
            if (!rs.next()) {
                conn.rollback();
                response.sendRedirect("transfer.jsp?error=notfound");
                return;
            }
            
            int toAccountId = rs.getInt("account_id");
            double toBalance = rs.getDouble("balance");
            double newToBalance = toBalance + amount;
            rs.close();
            stmt.close();
            
            // 5. Update sender account balance
            String updateFromSql = "UPDATE accounts SET balance = ? WHERE account_id = ?";
            stmt = conn.prepareStatement(updateFromSql);
            stmt.setDouble(1, newFromBalance);
            stmt.setInt(2, fromAccountId);
            stmt.executeUpdate();
            stmt.close();
            
            // 6. Update recipient account balance
            String updateToSql = "UPDATE accounts SET balance = ? WHERE account_id = ?";
            stmt = conn.prepareStatement(updateToSql);
            stmt.setDouble(1, newToBalance);
            stmt.setInt(2, toAccountId);
            stmt.executeUpdate();
            stmt.close();
            
            // 7. Record TRANSFER_OUT transaction for sender
            String transOutSql = "INSERT INTO transactions (account_id, transaction_type, amount, balance_after, description, reference_number) VALUES (?, 'TRANSFER_OUT', ?, ?, ?, ?)";
            stmt = conn.prepareStatement(transOutSql);
            stmt.setInt(1, fromAccountId);
            stmt.setDouble(2, amount);
            stmt.setDouble(3, newFromBalance);
            stmt.setString(4, description + " to " + toAccountNumber);
            stmt.setString(5, generateReferenceNumber());
            stmt.executeUpdate();
            stmt.close();
            
            // Small delay to ensure unique reference number
            try { Thread.sleep(2); } catch (InterruptedException e) {}
            
            // 8. Record TRANSFER_IN transaction for recipient
            String transInSql = "INSERT INTO transactions (account_id, transaction_type, amount, balance_after, description, reference_number) VALUES (?, 'TRANSFER_IN', ?, ?, ?, ?)";
            stmt = conn.prepareStatement(transInSql);
            stmt.setInt(1, toAccountId);
            stmt.setDouble(2, amount);
            stmt.setDouble(3, newToBalance);
            stmt.setString(4, description + " from " + fromAccountNumber);
            stmt.setString(5, generateReferenceNumber());
            stmt.executeUpdate();
            stmt.close();
            
            conn.commit(); // Commit all changes
            
            // Redirect with success
            response.sendRedirect("transfer.jsp?success=true");
            
        } catch (Exception e) {
            try {
                if (conn != null) {
                    conn.rollback();
                }
            } catch (Exception ex) {
                ex.printStackTrace();
            }
            e.printStackTrace();
            response.sendRedirect("transfer.jsp?error=true");
        } finally {
            try {
                if (rs != null) rs.close();
                if (stmt != null) stmt.close();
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