using System;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using Dal;  // Import the Dal namespace

namespace Bal
{
    public enum TypeOfError
    {
        Warning,
        ApplicationError
    }

    public class clsException : Exception
    {
        public DateTime Errortime { get; set; }
        public string ApplicationName { get; set; }
        public TypeOfError ErrorType { get; set; }
        public string ErrorPath { get; set; }
        public string ErrorStackTrace { get; set; }
        public string ErrorMessage { get; set; }
        public string InnerExceptionMsg { get; set; }
        public string UserID { get; set; }
        public string PCDetails { get; set; }
        public string Note { get; set; }
        public string DBName { get; set; }

        public clsException(Exception ex, TypeOfError _errorType) : base(ex.Message, ex)
        {
            this.Errortime = DateTime.Now;
            this.ApplicationName = ErrorLog.ApplicationName;
            this.ErrorPath = string.Empty;
            this.UserID = string.Empty;
            this.PCDetails = Environment.MachineName;
            this.Note = string.Empty;
            this.DBName = string.Empty;
            this.ErrorStackTrace = ex.StackTrace;
            this.ErrorMessage = ex.Message;
            if (ex.InnerException != null)
                this.InnerExceptionMsg = ex.InnerException.Message;
            this.ErrorType = _errorType;
        }
    }

    public static class ErrorLog
    {
        public static string ApplicationUserID { get; set; }
        public static string ApplicationName { get; set; }

        // Method to log errors to the database
        public static void LogErrorMessage(clsException ex)
        {
            string connectionString = "Data Source=TBS1\\SQLEXPRESS01;Initial Catalog=TBSEnergyMeter;Integrated Security=True;";

            SqlConnection con = new SqlConnection(connectionString);  // Ensure clsDAL.TSNConnection is valid
            try
            {
                SqlCommand cmd = new SqlCommand("spWriteErrorLog");
                con.Open();
                cmd.Connection = con;
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@ErrorDateTime", ex.Errortime);
                cmd.Parameters.AddWithValue("@ApplicationName", ApplicationName);
                cmd.Parameters.AddWithValue("@ErrorType", ex.ErrorType.ToString());
                cmd.Parameters.AddWithValue("@ErrorPath", ex.ErrorPath);
                cmd.Parameters.AddWithValue("@ErrorStackTrace", ex.ErrorStackTrace);
                cmd.Parameters.AddWithValue("@ErrorMessage", ex.ErrorMessage);
                cmd.Parameters.AddWithValue("@InnerException", ex.InnerExceptionMsg);
                cmd.Parameters.AddWithValue("@UserID", ApplicationUserID);
                cmd.Parameters.AddWithValue("@PCDetails", ex.PCDetails);
                cmd.Parameters.AddWithValue("@Note", ex.Note);

                int res = cmd.ExecuteNonQuery();
            }
            catch (Exception Ex)
            {
                // Pass the Exception object wrapped in clsException
                LogErrorToFile(new clsException(Ex, TypeOfError.ApplicationError)); 
            }
            finally
            {
                con.Close();
            }
        }

        // Method to log errors to a file
        private static void LogErrorToFile(clsException ex)
        {
            try
            {
                string folderPath = @"C:\inetpub\wwwroot\TSN\ProjectDocument";
                string logFileName = "ErrorLog_" + DateTime.Now.ToString("yyyyMMdd") + ".txt";
                string fullPath = Path.Combine(folderPath, logFileName);

                if (!Directory.Exists(folderPath))
                {
                    Directory.CreateDirectory(folderPath);
                }

                using (StreamWriter writer = new StreamWriter(fullPath, true))
                {
                    writer.WriteLine(@"[" + DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss") + "] Error occurred in Application: " + ex.ApplicationName);
                    writer.WriteLine(@"Error Type: " + ex.ErrorType);
                    writer.WriteLine(@"Error Path: " + ex.ErrorPath);
                    writer.WriteLine(@"Error Message: " + ex.ErrorMessage);
                    writer.WriteLine(@"Stack Trace: " + ex.ErrorStackTrace);
                    writer.WriteLine(@"Inner Exception: " + ex.InnerExceptionMsg);
                    writer.WriteLine(@"User ID: " + ex.UserID);
                    writer.WriteLine(@"PC Details: " + ex.PCDetails);
                    writer.WriteLine(@"Note: " + ex.Note);

                    // Optionally log the connection string to track its state (for debugging purposes)
                    writer.WriteLine(@"Connection String: " + clsDAL.TSNConnection);

                    writer.WriteLine(@"--------------------------------------------------------");
                }
            }
            catch (Exception fileEx)
            {
                // Log error if file logging fails (you may log this to another place)
                Console.WriteLine("Failed to log exception to file: " + fileEx.Message);
            }
        }

        // Method to log transaction errors to the database
        public static void LogTransactionErrorMessage(string TransactionName, string SalesOrderDetails, string ErrorMessage)
        {
            SqlConnection con = new SqlConnection(clsDAL.TSNConnection); // Ensure clsDAL.TSNConnection is valid
            try
            {
                SqlCommand cmd = new SqlCommand("spWriteErrorLog");
                con.Open();
                cmd.Connection = con;
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@ErrorDateTime", DateTime.Now);
                cmd.Parameters.AddWithValue("@ApplicationName", ApplicationName);
                cmd.Parameters.AddWithValue("@ErrorType", TransactionName);
                cmd.Parameters.AddWithValue("@ErrorPath", "clsUpdateProcess " + TransactionName);
                cmd.Parameters.AddWithValue("@ErrorStackTrace", "");
                cmd.Parameters.AddWithValue("@ErrorMessage", SalesOrderDetails + ":" + ErrorMessage);
                cmd.Parameters.AddWithValue("@InnerException", "");
                cmd.Parameters.AddWithValue("@UserID", ApplicationUserID);
                cmd.Parameters.AddWithValue("@PCDetails", Environment.MachineName);
                cmd.Parameters.AddWithValue("@Note", "");

                int res = cmd.ExecuteNonQuery();
            }
            catch (Exception Ex)
            {
                // Log the transaction error to file if database logging fails
                LogErrorToFile(new clsException(Ex, TypeOfError.ApplicationError));
            }
            finally
            {
                con.Close();
            }
        }
    }
}
