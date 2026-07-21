using System;
using System.Data.SqlClient;
using System.Globalization;

namespace Bal
{
    public static class SqlDataReaderHelper
    {
        // Get string safely
        public static string GetString(SqlDataReader reader, string columnName)
        {
            if (reader.HasColumn(columnName) && !reader.IsDBNull(reader.GetOrdinal(columnName)))
                return reader[columnName].ToString();
            return string.Empty;
        }

        // Get int safely
        public static int GetInt(SqlDataReader reader, string columnName)
        {
            if (reader.HasColumn(columnName) && !reader.IsDBNull(reader.GetOrdinal(columnName)))
                return Convert.ToInt32(reader[columnName]);
            return 0;
        }

        // Get double safely
        public static double GetDouble(SqlDataReader reader, string columnName)
        {
            if (reader.HasColumn(columnName) && !reader.IsDBNull(reader.GetOrdinal(columnName)))
                return Convert.ToDouble(reader[columnName]);
            return 0;
        }

        // Extension method to check if column exists
        public static bool HasColumn(this SqlDataReader reader, string columnName)
        {
            for (int i = 0; i < reader.FieldCount; i++)
            {
                if (reader.GetName(i).Equals(columnName, StringComparison.InvariantCultureIgnoreCase))
                    return true;
            }
            return false;
        }

        // Format amount with ₹ and Indian comma separator
        public static string FormatAmountDisplay(double amount)
        {
            return "₹ " + string.Format(
                new CultureInfo("en-IN"), "{0:N2}", amount
            );
        }

    }
}
