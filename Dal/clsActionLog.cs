using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Data.SqlClient;
using System.Data;
using System.IO;

namespace Dal
{
    public static class clsActionLog
    {
        public static int CompanyID = 1;
        public static decimal userID = 1;
        public static int menuID = 1;
        public static bool isTransactionForSet = false;

        public static string note = "";
        public static string pcName = "";
        public static string ipAddress = "";
        public static string macAddress = "";

        private static string GenerateSqlExecutableCommand(SqlCommand cmd)
        {
            StringBuilder sb = new StringBuilder();
            if (cmd != null)
            {


                // Start with EXEC command
                sb.Append("EXEC ");
                sb.Append(cmd.CommandText); // Stored Procedure Name
                sb.Append(" ");

                // Process parameters
                int seq = 0;
                foreach (SqlParameter param in cmd.Parameters)
                {
                    if (seq > 0)
                        sb.Append(", ");

                    sb.AppendFormat("@{0} = {1}{2}",
                        param.ParameterName.TrimStart('@'),
                        FormatSqlValue(param),
                        param.Direction == ParameterDirection.Output ? " OUTPUT" : "");

                    seq++;
                }
            }

            return sb.ToString() + ";";
        }

        private static string FormatSqlValue(SqlParameter param)
        {
            if (param.Value == DBNull.Value || param.Value == null)
                return "NULL";

            if (param.SqlDbType == SqlDbType.VarChar ||
                param.SqlDbType == SqlDbType.NVarChar ||
                param.SqlDbType == SqlDbType.Char ||
                param.SqlDbType == SqlDbType.Text)
            {
                return "'" + param.Value.ToString().Replace("'", "''") + "'"; // Escape single quotes
            }

            return param.Value.ToString(); // Return value as is for numeric types
        }

        public static void WriteActionLog(SqlCommand cmd, bool isExecute = false)
        {


            try
            {
                string commandName = cmd.CommandText;
                string commandWithParameters = "";
                commandWithParameters = GenerateSqlExecutableCommand(cmd);
                SqlCommand cmdTemp = new SqlCommand("InsertUserActionLog");
                cmdTemp.CommandType = CommandType.StoredProcedure;

                // Add parameters
                cmdTemp.Parameters.AddWithValue("@CompanyID", CompanyID);
                cmdTemp.Parameters.AddWithValue("@UserID", userID);
                cmdTemp.Parameters.AddWithValue("@MenuID", menuID);
                cmdTemp.Parameters.AddWithValue("@IsTransactionForSet", isExecute ? 1 : 0);
                cmdTemp.Parameters.AddWithValue("@CommandName", commandName);
                cmdTemp.Parameters.AddWithValue("@CommandWithParameters", commandWithParameters);
                cmdTemp.Parameters.AddWithValue("@Note", (object)note ?? DBNull.Value);
                cmdTemp.Parameters.AddWithValue("@PCName", Environment.MachineName);
                cmdTemp.Parameters.AddWithValue("@IPAddress", GetLocalIPAddress());
                cmdTemp.Parameters.AddWithValue("@MACAddress", GetMACAddress());

                clsDAL.ExecuteforLog(cmdTemp);

                Console.WriteLine("Log entry inserted successfully.");
            }
            catch (Exception ex)
            {
                string fallbackPath = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "TestLog.txt");
                File.WriteAllText(fallbackPath, ex.Message);
            }

        }

        private static string GetLocalIPAddress()
        {
            var host = System.Net.Dns.GetHostEntry(System.Net.Dns.GetHostName());
            foreach (var ip in host.AddressList)
            {
                if (ip.AddressFamily == System.Net.Sockets.AddressFamily.InterNetwork)
                {
                    return ip.ToString();
                }
            }
            return "127.0.0.1";
        }

        // Helper to get MAC Address
        private static string GetMACAddress()
        {
            var nic = System.Net.NetworkInformation.NetworkInterface.GetAllNetworkInterfaces()
                      .FirstOrDefault(n => n.OperationalStatus == System.Net.NetworkInformation.OperationalStatus.Up
                                        && n.NetworkInterfaceType != System.Net.NetworkInformation.NetworkInterfaceType.Loopback);

            // Return MAC if found, else fallback
            return nic != null ? nic.GetPhysicalAddress().ToString() : "00:00:00:00:00:00";
        }

    }
}
