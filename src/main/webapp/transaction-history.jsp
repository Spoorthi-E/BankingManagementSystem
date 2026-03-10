<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="com.bank.util.DBConnection" %>
<%
    // Check if user is logged in
    if (session.getAttribute("username") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    Integer userId = (Integer) session.getAttribute("userId");
    
    // Get filter parameters
    String filterAccount = request.getParameter("accountId");
    String filterType = request.getParameter("type");
    String filterFromDate = request.getParameter("fromDate");
    String filterToDate = request.getParameter("toDate");
    String searchText = request.getParameter("search");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Transaction History - Banking System</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: #f5f5f5;
        }
        
        .navbar {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 20px 40px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        
        .navbar h1 {
            font-size: 24px;
        }
        
        .back-btn {
            background: white;
            color: #667eea;
            padding: 10px 20px;
            border: none;
            border-radius: 5px;
            cursor: pointer;
            font-weight: 600;
            text-decoration: none;
        }
        
        .container {
            max-width: 1200px;
            margin: 40px auto;
            padding: 0 20px;
        }
        
        .filters-card {
            background: white;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            margin-bottom: 20px;
        }
        
        .filters-card h3 {
            color: #333;
            margin-bottom: 20px;
        }
        
        .filter-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 15px;
            margin-bottom: 20px;
        }
        
        .filter-item {
            display: flex;
            flex-direction: column;
        }
        
        .filter-item label {
            font-size: 14px;
            color: #666;
            margin-bottom: 5px;
        }
        
        .filter-item select,
        .filter-item input {
            padding: 10px;
            border: 1px solid #ddd;
            border-radius: 5px;
            font-size: 14px;
        }
        
        .filter-actions {
            display: flex;
            gap: 10px;
        }
        
        .btn-filter {
            background: #667eea;
            color: white;
            padding: 10px 20px;
            border: none;
            border-radius: 5px;
            cursor: pointer;
            font-weight: 600;
        }
        
        .btn-reset {
            background: #f44336;
            color: white;
            padding: 10px 20px;
            border: none;
            border-radius: 5px;
            cursor: pointer;
            font-weight: 600;
        }
        
        .transactions-card {
            background: white;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        
        .transactions-card h3 {
            color: #333;
            margin-bottom: 20px;
        }
        
        .transactions-table {
            width: 100%;
            border-collapse: collapse;
        }
        
        .transactions-table th {
            background: #f9f9f9;
            padding: 15px;
            text-align: left;
            font-weight: 600;
            color: #333;
            border-bottom: 2px solid #ddd;
        }
        
        .transactions-table td {
            padding: 15px;
            border-bottom: 1px solid #eee;
            color: #666;
        }
        
        .transactions-table tr:hover {
            background: #f9f9f9;
        }
        
        .trans-type {
            display: inline-block;
            padding: 5px 10px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
        }
        
        .type-deposit {
            background: #e8f5e9;
            color: #2e7d32;
        }
        
        .type-withdrawal {
            background: #ffebee;
            color: #c62828;
        }
        
        .type-transfer-in {
            background: #e3f2fd;
            color: #1565c0;
        }
        
        .type-transfer-out {
            background: #fff3e0;
            color: #e65100;
        }
        
        .amount-credit {
            color: #4caf50;
            font-weight: 700;
        }
        
        .amount-debit {
            color: #f44336;
            font-weight: 700;
        }
        
        .no-transactions {
            text-align: center;
            padding: 40px;
            color: #999;
        }
        
        .summary-stats {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 15px;
            margin-bottom: 20px;
        }
        
        .stat-box {
            background: #f9f9f9;
            padding: 15px;
            border-radius: 5px;
            text-align: center;
        }
        
        .stat-box label {
            font-size: 12px;
            color: #666;
            display: block;
            margin-bottom: 5px;
        }
        
        .stat-box .value {
            font-size: 20px;
            font-weight: 700;
            color: #333;
        }
    </style>
</head>
<body>
    <div class="navbar">
        <h1>📜 Transaction History</h1>
        <a href="dashboard.jsp" class="back-btn">← Back to Dashboard</a>
    </div>
    
    <div class="container">
        <div class="filters-card">
            <h3>🔍 Filter Transactions</h3>
            <form method="get" action="transaction-history.jsp">
                <div class="filter-grid">
                    <div class="filter-item">
                        <label>Account</label>
                        <select name="accountId">
                            <option value="">All Accounts</option>
                            <%
                            try {
                                Connection conn = DBConnection.getConnection();
                                String accountSql = "SELECT account_id, account_number, account_type FROM accounts WHERE user_id = ? AND status = 'ACTIVE'";
                                PreparedStatement accountStmt = conn.prepareStatement(accountSql);
                                accountStmt.setInt(1, userId);
                                ResultSet accountRs = accountStmt.executeQuery();
                                
                                while (accountRs.next()) {
                                    String selected = (filterAccount != null && filterAccount.equals(String.valueOf(accountRs.getInt("account_id")))) ? "selected" : "";
                            %>
                                <option value="<%= accountRs.getInt("account_id") %>" <%= selected %>><%= accountRs.getString("account_type") %> - <%= accountRs.getString("account_number") %></option>
                            <%
                                }
                                accountRs.close();
                                accountStmt.close();
                                conn.close();
                            } catch (Exception e) {
                                e.printStackTrace();
                            }
                            %>
                        </select>
                    </div>
                    
                    <div class="filter-item">
                        <label>Transaction Type</label>
                        <select name="type">
                            <option value="">All Types</option>
                            <option value="DEPOSIT" <%= "DEPOSIT".equals(filterType) ? "selected" : "" %>>Deposit</option>
                            <option value="WITHDRAWAL" <%= "WITHDRAWAL".equals(filterType) ? "selected" : "" %>>Withdrawal</option>
                            <option value="TRANSFER_IN" <%= "TRANSFER_IN".equals(filterType) ? "selected" : "" %>>Transfer In</option>
                            <option value="TRANSFER_OUT" <%= "TRANSFER_OUT".equals(filterType) ? "selected" : "" %>>Transfer Out</option>
                        </select>
                    </div>
                    
                    <div class="filter-item">
                        <label>From Date</label>
                        <input type="date" name="fromDate" value="<%= filterFromDate != null ? filterFromDate : "" %>">
                    </div>
                    
                    <div class="filter-item">
                        <label>To Date</label>
                        <input type="date" name="toDate" value="<%= filterToDate != null ? filterToDate : "" %>">
                    </div>
                    
                    <div class="filter-item">
                        <label>Search</label>
                        <input type="text" name="search" placeholder="Description or Ref No." value="<%= searchText != null ? searchText : "" %>">
                    </div>
                </div>
                
                <div class="filter-actions">
                    <button type="submit" class="btn-filter">Apply Filters</button>
                    <button type="button" class="btn-reset" onclick="window.location.href='transaction-history.jsp'">Reset</button>
                </div>
            </form>
        </div>
        
        <div class="transactions-card">
            <%
            // Calculate summary statistics
            int totalCount = 0;
            double totalDeposits = 0;
            double totalWithdrawals = 0;
            double totalTransfersIn = 0;
            double totalTransfersOut = 0;
            
            try {
                Connection conn = DBConnection.getConnection();
                
                // Build dynamic SQL based on filters
                StringBuilder sql = new StringBuilder("SELECT t.*, a.account_number, a.account_type FROM transactions t ");
                sql.append("INNER JOIN accounts a ON t.account_id = a.account_id ");
                sql.append("WHERE a.user_id = ? ");
                
                if (filterAccount != null && !filterAccount.isEmpty()) {
                    sql.append("AND t.account_id = ? ");
                }
                if (filterType != null && !filterType.isEmpty()) {
                    sql.append("AND t.transaction_type = ? ");
                }
                if (filterFromDate != null && !filterFromDate.isEmpty()) {
                    sql.append("AND DATE(t.transaction_date) >= ? ");
                }
                if (filterToDate != null && !filterToDate.isEmpty()) {
                    sql.append("AND DATE(t.transaction_date) <= ? ");
                }
                if (searchText != null && !searchText.isEmpty()) {
                    sql.append("AND (t.description LIKE ? OR t.reference_number LIKE ?) ");
                }
                
                sql.append("ORDER BY t.transaction_date DESC");
                
                PreparedStatement stmt = conn.prepareStatement(sql.toString());
                int paramIndex = 1;
                stmt.setInt(paramIndex++, userId);
                
                if (filterAccount != null && !filterAccount.isEmpty()) {
                    stmt.setInt(paramIndex++, Integer.parseInt(filterAccount));
                }
                if (filterType != null && !filterType.isEmpty()) {
                    stmt.setString(paramIndex++, filterType);
                }
                if (filterFromDate != null && !filterFromDate.isEmpty()) {
                    stmt.setString(paramIndex++, filterFromDate);
                }
                if (filterToDate != null && !filterToDate.isEmpty()) {
                    stmt.setString(paramIndex++, filterToDate);
                }
                if (searchText != null && !searchText.isEmpty()) {
                    stmt.setString(paramIndex++, "%" + searchText + "%");
                    stmt.setString(paramIndex++, "%" + searchText + "%");
                }
                
                ResultSet rs = stmt.executeQuery();
                
                // Calculate statistics
                while (rs.next()) {
                    totalCount++;
                    String transType = rs.getString("transaction_type");
                    double amount = rs.getDouble("amount");
                    
                    if ("DEPOSIT".equals(transType) || "TRANSFER_IN".equals(transType)) {
                        if ("DEPOSIT".equals(transType)) totalDeposits += amount;
                        if ("TRANSFER_IN".equals(transType)) totalTransfersIn += amount;
                    } else {
                        if ("WITHDRAWAL".equals(transType)) totalWithdrawals += amount;
                        if ("TRANSFER_OUT".equals(transType)) totalTransfersOut += amount;
                    }
                }
                rs.close();
                stmt.close();
            %>
            
            <div class="summary-stats">
                <div class="stat-box">
                    <label>Total Transactions</label>
                    <div class="value"><%= totalCount %></div>
                </div>
                <div class="stat-box">
                    <label>Total Deposits</label>
                    <div class="value" style="color: #4caf50;">₹<%= String.format("%.2f", totalDeposits) %></div>
                </div>
                <div class="stat-box">
                    <label>Total Withdrawals</label>
                    <div class="value" style="color: #f44336;">₹<%= String.format("%.2f", totalWithdrawals) %></div>
                </div>
                <div class="stat-box">
                    <label>Net Transfer</label>
                    <div class="value" style="color: #2196F3;">₹<%= String.format("%.2f", (totalTransfersIn - totalTransfersOut)) %></div>
                </div>
            </div>
            
            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px;">
		    <h3 style="margin: 0;">All Transactions</h3>
		    <%
		    if (filterAccount != null && !filterAccount.isEmpty()) {
		    %>
		        <a href="GenerateStatementServlet?accountId=<%= filterAccount %><%= (filterFromDate != null && !filterFromDate.isEmpty()) ? "&fromDate=" + filterFromDate : "" %><%= (filterToDate != null && !filterToDate.isEmpty()) ? "&toDate=" + filterToDate : "" %>" 
		           class="btn-filter" style="text-decoration: none; display: inline-block;">
		            📄 Download PDF
		        </a>
		    <%
		    }
		    %>
		</div>
		            
            <%
                if (totalCount > 0) {
            %>
                <table class="transactions-table">
                    <thead>
                        <tr>
                            <th>Date & Time</th>
                            <th>Account</th>
                            <th>Type</th>
                            <th>Description</th>
                            <th>Reference</th>
                            <th>Amount</th>
                            <th>Balance After</th>
                        </tr>
                    </thead>
                    <tbody>
            <%
                    // Query again for display
                    PreparedStatement stmt2 = conn.prepareStatement(sql.toString());
                    paramIndex = 1;
                    stmt2.setInt(paramIndex++, userId);
                    
                    if (filterAccount != null && !filterAccount.isEmpty()) {
                        stmt2.setInt(paramIndex++, Integer.parseInt(filterAccount));
                    }
                    if (filterType != null && !filterType.isEmpty()) {
                        stmt2.setString(paramIndex++, filterType);
                    }
                    if (filterFromDate != null && !filterFromDate.isEmpty()) {
                        stmt2.setString(paramIndex++, filterFromDate);
                    }
                    if (filterToDate != null && !filterToDate.isEmpty()) {
                        stmt2.setString(paramIndex++, filterToDate);
                    }
                    if (searchText != null && !searchText.isEmpty()) {
                        stmt2.setString(paramIndex++, "%" + searchText + "%");
                        stmt2.setString(paramIndex++, "%" + searchText + "%");
                    }
                    
                    ResultSet rs2 = stmt2.executeQuery();
                    
                    while (rs2.next()) {
                        String transType = rs2.getString("transaction_type");
                        String typeClass = "";
                        String amountClass = "";
                        String sign = "";
                        
                        if ("DEPOSIT".equals(transType)) {
                            typeClass = "type-deposit";
                            amountClass = "amount-credit";
                            sign = "+";
                        } else if ("WITHDRAWAL".equals(transType)) {
                            typeClass = "type-withdrawal";
                            amountClass = "amount-debit";
                            sign = "-";
                        } else if ("TRANSFER_IN".equals(transType)) {
                            typeClass = "type-transfer-in";
                            amountClass = "amount-credit";
                            sign = "+";
                        } else {
                            typeClass = "type-transfer-out";
                            amountClass = "amount-debit";
                            sign = "-";
                        }
            %>
                        <tr>
                            <td><%= rs2.getString("transaction_date") %></td>
                            <td><%= rs2.getString("account_type") %><br><small><%= rs2.getString("account_number") %></small></td>
                            <td><span class="trans-type <%= typeClass %>"><%= transType.replace("_", " ") %></span></td>
                            <td><%= rs2.getString("description") %></td>
                            <td><small><%= rs2.getString("reference_number") %></small></td>
                            <td class="<%= amountClass %>"><%= sign %>₹<%= String.format("%.2f", rs2.getDouble("amount")) %></td>
                            <td>₹<%= String.format("%.2f", rs2.getDouble("balance_after")) %></td>
                        </tr>
            <%
                    }
                    rs2.close();
                    stmt2.close();
            %>
                    </tbody>
                </table>
            <%
                } else {
            %>
                <div class="no-transactions">
                    <p>No transactions found matching your filters.</p>
                </div>
            <%
                }
                
                conn.close();
            } catch (Exception e) {
                e.printStackTrace();
            }
            %>
        </div>
    </div>
</body>
</html>