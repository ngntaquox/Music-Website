package db;

import java.sql.*;

public class DBContext {

    private static final String URL = "jdbc:sqlserver://localhost:1433;databaseName=MusicDB;encrypt=false;trustServerCertificate=true";
    private static final String USER = "sa";
    private static final String PASS = "123";

    static {
        try {
            Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
        } catch (ClassNotFoundException e) {
            throw new RuntimeException(e);
        }
    }

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(URL, USER, PASS);
    }

    public ResultSet executeSelectQuery(String query, Object[] params) throws SQLException {

        PreparedStatement statement = this.getConnection().prepareStatement(query);
        if (params != null) {
            for (int i = 0; i < params.length; i++) {
                statement.setObject(i + 1, params[i]);
            }
        }
        return statement.executeQuery();

    }

    public int executeQuery(String query, Object[] params) throws SQLException {

        PreparedStatement statement = this.getConnection().prepareStatement(query);
        if (params.length > 0) {
            for (int i = 0; i < params.length; i++) {
                statement.setObject(i + 1, params[i]);
            }
        }
        return statement.executeUpdate();

    }
}
