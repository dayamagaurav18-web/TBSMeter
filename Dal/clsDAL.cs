using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;

namespace Dal
{
    public static class clsDAL
    {
        public static string TSNConnection { get; set; }
        private static readonly string connection;

        // Static constructor to initialize the connection string
        static clsDAL()
        {
            connection = ConfigurationManager.ConnectionStrings["TSNConnection"].ConnectionString;
        }

        /// <summary>
        /// Returns DataTable (easy to use but slower for large results).
        /// </summary>
        public static DataTable GetData(SqlCommand cmd)
        {
            DataTable dataTable = new DataTable();
            try
            {
                using (SqlConnection sqlConnection = new SqlConnection(connection))
                {
                    cmd.Connection = sqlConnection;
                    clsActionLog.WriteActionLog(cmd); // Optional logging

                    using (SqlDataAdapter sda = new SqlDataAdapter(cmd))
                    {
                        sda.Fill(dataTable);
                    }
                }
            }
            catch (Exception ex)
            {
                Console.WriteLine("Error: " + ex.Message);
                Console.WriteLine("StackTrace: " + ex.StackTrace);
                throw;
            }

            return dataTable;
        }

        /// <summary>
        /// Returns SqlDataReader (much faster, forward-only stream).
        /// </summary>
        public static SqlDataReader GetDataReader(SqlCommand cmd, bool writeActionLog = true)
        {
            SqlConnection sqlConnection = new SqlConnection(connection);
            cmd.Connection = sqlConnection;
            if (writeActionLog)
            {
                clsActionLog.WriteActionLog(cmd);
            }

            try
            {
                sqlConnection.Open();
                // Reader will close connection when disposed
                return cmd.ExecuteReader(CommandBehavior.CloseConnection);
            }
            catch (Exception ex)
            {
                sqlConnection.Dispose();
                Console.WriteLine("Error: " + ex.Message);
                Console.WriteLine("StackTrace: " + ex.StackTrace);
                throw;
            }
        }

        /// <summary>
        /// Execute INSERT/UPDATE/DELETE command.
        /// </summary>
        public static bool Execute(SqlCommand cmd)
        {
            try
            {
                using (SqlConnection sqlConnection = new SqlConnection(connection))
                {
                    clsActionLog.WriteActionLog(cmd, true);
                    sqlConnection.Open();
                    cmd.Connection = sqlConnection;
                    return cmd.ExecuteNonQuery() > 0;
                }
            }
            catch (Exception ex)
            {
                Console.WriteLine("Error: " + ex.Message);
                Console.WriteLine("StackTrace: " + ex.StackTrace);
                throw;
            }
        }

        /// <summary>
        /// Execute without logging (for log tables).
        /// </summary>
        public static bool ExecuteforLog(SqlCommand cmd)
        {
            try
            {
                using (SqlConnection sqlConnection = new SqlConnection(connection))
                {
                    sqlConnection.Open();
                    cmd.Connection = sqlConnection;
                    return cmd.ExecuteNonQuery() > 0;
                }
            }
            catch (Exception ex)
            {
                Console.WriteLine("Error: " + ex.Message);
                Console.WriteLine("StackTrace: " + ex.StackTrace);
                throw;
            }
        }

        /// <summary>
        /// Execute command and allow ref parameters.
        /// </summary>
        public static bool ExecuteWithRef(ref SqlCommand cmd)
        {
            try
            {
                using (SqlConnection sqlConnection = new SqlConnection(connection))
                {
                    clsActionLog.WriteActionLog(cmd, true);
                    sqlConnection.Open();
                    cmd.Connection = sqlConnection;
                    return cmd.ExecuteNonQuery() > 0;
                }
            }
            catch (Exception ex)
            {
                Console.WriteLine("Error: " + ex.Message);
                Console.WriteLine("StackTrace: " + ex.StackTrace);
                throw;
            }
        }
    }
}
