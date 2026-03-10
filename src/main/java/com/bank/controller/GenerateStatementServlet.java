package com.bank.controller;

import java.io.IOException;
import java.io.OutputStream;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.text.SimpleDateFormat;
import java.util.Date;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.bank.util.DBConnection;
import com.itextpdf.text.BaseColor;
import com.itextpdf.text.Document;
import com.itextpdf.text.Element;
import com.itextpdf.text.Font;
import com.itextpdf.text.PageSize;
import com.itextpdf.text.Paragraph;
import com.itextpdf.text.Phrase;
import com.itextpdf.text.pdf.PdfPCell;
import com.itextpdf.text.pdf.PdfPTable;
import com.itextpdf.text.pdf.PdfWriter;

@WebServlet("/GenerateStatementServlet")
public class GenerateStatementServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        Integer userId = (Integer) session.getAttribute("userId");
        String username = (String) session.getAttribute("username");
        
        // Check if user is logged in
        if (userId == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        
        String accountIdParam = request.getParameter("accountId");
        String fromDate = request.getParameter("fromDate");
        String toDate = request.getParameter("toDate");
        
        if (accountIdParam == null) {
            response.sendRedirect("transaction-history.jsp");
            return;
        }
        
        int accountId = Integer.parseInt(accountIdParam);
        
        Connection conn = null;
        PreparedStatement stmt = null;
        ResultSet rs = null;
        
        try {
            conn = DBConnection.getConnection();
            
            // Get account details
            String accountSql = "SELECT * FROM accounts WHERE account_id = ? AND user_id = ?";
            stmt = conn.prepareStatement(accountSql);
            stmt.setInt(1, accountId);
            stmt.setInt(2, userId);
            rs = stmt.executeQuery();
            
            if (!rs.next()) {
                response.sendRedirect("transaction-history.jsp?error=invalid");
                return;
            }
            
            String accountNumber = rs.getString("account_number");
            String accountType = rs.getString("account_type");
            double currentBalance = rs.getDouble("balance");
            String createdAt = rs.getString("created_at");
            
            rs.close();
            stmt.close();
            
            // Get user details
            String userSql = "SELECT full_name, email, phone_number FROM users WHERE user_id = ?";
            stmt = conn.prepareStatement(userSql);
            stmt.setInt(1, userId);
            rs = stmt.executeQuery();
            
            String fullName = "";
            String email = "";
            String phone = "";
            
            if (rs.next()) {
                fullName = rs.getString("full_name");
                email = rs.getString("email");
                phone = rs.getString("phone_number");
            }
            
            rs.close();
            stmt.close();
            
            // Set response headers for PDF download
            response.setContentType("application/pdf");
            response.setHeader("Content-Disposition", "attachment; filename=\"statement_" + accountNumber + ".pdf\"");
            
            // Create PDF document
            Document document = new Document(PageSize.A4, 50, 50, 50, 50);
            OutputStream out = response.getOutputStream();
            PdfWriter.getInstance(document, out);
            
            document.open();
            
            // Fonts
            Font titleFont = new Font(Font.FontFamily.HELVETICA, 18, Font.BOLD, BaseColor.DARK_GRAY);
            Font headerFont = new Font(Font.FontFamily.HELVETICA, 12, Font.BOLD, BaseColor.BLACK);
            Font normalFont = new Font(Font.FontFamily.HELVETICA, 10, Font.NORMAL, BaseColor.BLACK);
            Font smallFont = new Font(Font.FontFamily.HELVETICA, 8, Font.NORMAL, BaseColor.DARK_GRAY);
            
            // Bank Header
            Paragraph bankName = new Paragraph("BANKING SYSTEM", titleFont);
            bankName.setAlignment(Element.ALIGN_CENTER);
            document.add(bankName);
            
            Paragraph statementTitle = new Paragraph("Account Statement", headerFont);
            statementTitle.setAlignment(Element.ALIGN_CENTER);
            statementTitle.setSpacingAfter(20);
            document.add(statementTitle);
            
            // Account Information
            PdfPTable accountTable = new PdfPTable(2);
            accountTable.setWidthPercentage(100);
            accountTable.setSpacingAfter(20);
            
            addCell(accountTable, "Account Holder:", headerFont);
            addCell(accountTable, fullName, normalFont);
            
            addCell(accountTable, "Account Number:", headerFont);
            addCell(accountTable, accountNumber, normalFont);
            
            addCell(accountTable, "Account Type:", headerFont);
            addCell(accountTable, accountType, normalFont);
            
            addCell(accountTable, "Email:", headerFont);
            addCell(accountTable, email, normalFont);
            
            addCell(accountTable, "Phone:", headerFont);
            addCell(accountTable, phone, normalFont);
            
            addCell(accountTable, "Current Balance:", headerFont);
            addCell(accountTable, "₹" + String.format("%.2f", currentBalance), normalFont);
            
            SimpleDateFormat sdf = new SimpleDateFormat("dd-MMM-yyyy");
            addCell(accountTable, "Statement Generated:", headerFont);
            addCell(accountTable, sdf.format(new Date()), normalFont);
            
            if (fromDate != null && !fromDate.isEmpty()) {
                addCell(accountTable, "Period From:", headerFont);
                addCell(accountTable, fromDate, normalFont);
            }
            
            if (toDate != null && !toDate.isEmpty()) {
                addCell(accountTable, "Period To:", headerFont);
                addCell(accountTable, toDate, normalFont);
            }
            
            document.add(accountTable);
            
            // Transaction Table Header
            Paragraph transTitle = new Paragraph("Transaction History", headerFont);
            transTitle.setSpacingBefore(10);
            transTitle.setSpacingAfter(10);
            document.add(transTitle);
            
            // Transaction Table
            PdfPTable transTable = new PdfPTable(6);
            transTable.setWidthPercentage(100);
            transTable.setWidths(new float[]{2, 1.5f, 2.5f, 2, 1.5f, 1.5f});
            
            // Table Headers
            addHeaderCell(transTable, "Date & Time", headerFont);
            addHeaderCell(transTable, "Type", headerFont);
            addHeaderCell(transTable, "Description", headerFont);
            addHeaderCell(transTable, "Reference", headerFont);
            addHeaderCell(transTable, "Amount", headerFont);
            addHeaderCell(transTable, "Balance", headerFont);
            
            // Get transactions
            StringBuilder transSql = new StringBuilder("SELECT * FROM transactions WHERE account_id = ? ");
            
            if (fromDate != null && !fromDate.isEmpty()) {
                transSql.append("AND DATE(transaction_date) >= ? ");
            }
            if (toDate != null && !toDate.isEmpty()) {
                transSql.append("AND DATE(transaction_date) <= ? ");
            }
            
            transSql.append("ORDER BY transaction_date DESC");
            
            stmt = conn.prepareStatement(transSql.toString());
            int paramIndex = 1;
            stmt.setInt(paramIndex++, accountId);
            
            if (fromDate != null && !fromDate.isEmpty()) {
                stmt.setString(paramIndex++, fromDate);
            }
            if (toDate != null && !toDate.isEmpty()) {
                stmt.setString(paramIndex++, toDate);
            }
            
            rs = stmt.executeQuery();
            
            double totalDebit = 0;
            double totalCredit = 0;
            int transCount = 0;
            
            while (rs.next()) {
                transCount++;
                String transType = rs.getString("transaction_type");
                double amount = rs.getDouble("amount");
                
                addCell(transTable, rs.getString("transaction_date"), smallFont);
                addCell(transTable, transType.replace("_", " "), smallFont);
                addCell(transTable, rs.getString("description"), smallFont);
                addCell(transTable, rs.getString("reference_number"), smallFont);
                
                if ("DEPOSIT".equals(transType) || "TRANSFER_IN".equals(transType)) {
                    totalCredit += amount;
                    addCell(transTable, "+₹" + String.format("%.2f", amount), smallFont, BaseColor.GREEN);
                } else {
                    totalDebit += amount;
                    addCell(transTable, "-₹" + String.format("%.2f", amount), smallFont, BaseColor.RED);
                }
                
                addCell(transTable, "₹" + String.format("%.2f", rs.getDouble("balance_after")), smallFont);
            }
            
            if (transCount == 0) {
                PdfPCell noDataCell = new PdfPCell(new Phrase("No transactions found for the selected period", normalFont));
                noDataCell.setColspan(6);
                noDataCell.setHorizontalAlignment(Element.ALIGN_CENTER);
                noDataCell.setPadding(10);
                transTable.addCell(noDataCell);
            }
            
            document.add(transTable);
            
            // Summary
            if (transCount > 0) {
                Paragraph summaryTitle = new Paragraph("Summary", headerFont);
                summaryTitle.setSpacingBefore(20);
                summaryTitle.setSpacingAfter(10);
                document.add(summaryTitle);
                
                PdfPTable summaryTable = new PdfPTable(2);
                summaryTable.setWidthPercentage(50);
                summaryTable.setHorizontalAlignment(Element.ALIGN_RIGHT);
                
                addCell(summaryTable, "Total Credits:", headerFont);
                addCell(summaryTable, "₹" + String.format("%.2f", totalCredit), normalFont, BaseColor.GREEN);
                
                addCell(summaryTable, "Total Debits:", headerFont);
                addCell(summaryTable, "₹" + String.format("%.2f", totalDebit), normalFont, BaseColor.RED);
                
                addCell(summaryTable, "Total Transactions:", headerFont);
                addCell(summaryTable, String.valueOf(transCount), normalFont);
                
                document.add(summaryTable);
            }
            
            // Footer
            Paragraph footer = new Paragraph("\n\nThis is a computer-generated statement and does not require a signature.", smallFont);
            footer.setAlignment(Element.ALIGN_CENTER);
            document.add(footer);
            
            document.close();
            
            rs.close();
            stmt.close();
            conn.close();
            
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("transaction-history.jsp?error=pdf");
        }
    }
    
    private void addCell(PdfPTable table, String text, Font font) {
        PdfPCell cell = new PdfPCell(new Phrase(text, font));
        cell.setPadding(5);
        cell.setBorder(PdfPCell.NO_BORDER);
        table.addCell(cell);
    }
    
    private void addCell(PdfPTable table, String text, Font font, BaseColor color) {
        PdfPCell cell = new PdfPCell(new Phrase(text, font));
        cell.setPadding(5);
        cell.setBorder(PdfPCell.NO_BORDER);
        cell.setBackgroundColor(new BaseColor(color.getRed(), color.getGreen(), color.getBlue(), 50));
        table.addCell(cell);
    }
    
    private void addHeaderCell(PdfPTable table, String text, Font font) {
        PdfPCell cell = new PdfPCell(new Phrase(text, font));
        cell.setPadding(8);
        cell.setBackgroundColor(new BaseColor(102, 126, 234));
        cell.setHorizontalAlignment(Element.ALIGN_CENTER);
        Font whiteFont = new Font(font);
        whiteFont.setColor(BaseColor.WHITE);
        cell.setPhrase(new Phrase(text, whiteFont));
        table.addCell(cell);
    }
}