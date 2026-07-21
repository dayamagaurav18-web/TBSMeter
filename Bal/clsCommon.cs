using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Data;
using System.Configuration;
using System.Data.SqlClient;
using System.Data.SqlTypes;
using Dal;
using System.Reflection;

namespace Bal
{
    public static class clsCommon
    {
        public static DataTable RemoveSpacesFromColumnNames(DataTable dtInput)
        {
            DataTable dtResult = dtInput;

            if (dtResult != null)
            {
                foreach (DataColumn column in dtResult.Columns)
                {
                    column.ColumnName = column.ColumnName.Replace(" ", "").Trim();
                }
                dtResult.AcceptChanges();
            }
            return dtResult;
        }

        public static string MaskSensitiveVendorInfo(string MaskingValues)
        {
            try
            {
                if (string.IsNullOrEmpty(MaskingValues) || MaskingValues.Length <= 4)
                    return MaskingValues;

                int maskLength = MaskingValues.Length - 4;
                return new string('*', maskLength) + MaskingValues.Substring(maskLength);
            }
            catch (clsException objEx)
            {
                objEx.ErrorPath += "\\" + MethodBase.GetCurrentMethod().DeclaringType.Name
                                   + "." + MethodBase.GetCurrentMethod().Name + "()";
                throw objEx;
            }
            catch (Exception ex)
            {
                clsException objEx = new clsException(ex, TypeOfError.ApplicationError);
                objEx.ErrorPath += "\\" + MethodBase.GetCurrentMethod().DeclaringType.Name
                                   + "." + MethodBase.GetCurrentMethod().Name + "()";
                throw objEx;
            }
        }


        public static string UnmaskSensitiveVendorInfo(string maskedValue, string originalValue)
        {
            try
            {
                // Validate
                if (string.IsNullOrEmpty(maskedValue) || string.IsNullOrEmpty(originalValue))
                    return maskedValue;

                // If not masked or already original
                if (!maskedValue.Contains("*"))
                    return maskedValue;

                // Return original
                return originalValue;
            }
            catch (clsException objEx)
            {
                objEx.ErrorPath += "\\" + MethodBase.GetCurrentMethod().DeclaringType.Name
                                   + "." + MethodBase.GetCurrentMethod().Name + "()";
                throw objEx;
            }
            catch (Exception ex)
            {
                clsException objEx = new clsException(ex, TypeOfError.ApplicationError);
                objEx.ErrorPath += "\\" + MethodBase.GetCurrentMethod().DeclaringType.Name
                                   + "." + MethodBase.GetCurrentMethod().Name + "()";
                throw objEx;
            }
        }

        /// <summary>
        /// Set Encrypted Value
        /// </summary>
        /// <param name="input"></param>
        /// <returns></returns>
        public static string SetEncryptedValue(string input)
        {
            try
            {
                if (string.IsNullOrEmpty(input))
                    return string.Empty;

                clsEncryption encryptor = new clsEncryption();
                encryptor.EncryptionKey = input;
                return encryptor.Encrypt();
            }
            catch (clsException objEx)
            {
                objEx.ErrorPath += "\\" + MethodBase.GetCurrentMethod().DeclaringType.Name + "." + MethodBase.GetCurrentMethod().Name + "()";
                throw objEx;  //ErrorLog.LogErrorMessage(objEx);
            }
            catch (Exception ex)
            {
                clsException objEx = new clsException(ex, TypeOfError.ApplicationError);
                objEx.ErrorPath += "\\" + MethodBase.GetCurrentMethod().DeclaringType.Name + "." + MethodBase.GetCurrentMethod().Name + "()";
                throw objEx; 
            }
        }

        /// <summary>
        /// Get Decrypt Value
        /// </summary>
        /// <param name="table"></param>
        /// <param name="columnName"></param>
        /// <param name="decrypt"></param>
        /// <returns></returns>
        public static string GetDecryptValue(DataTable table, string columnName, bool decrypt = false)
        {
            if (table.Columns.Contains(columnName) && !Convert.IsDBNull(table.Rows[0][columnName]))
            {
                string value = Convert.ToString(table.Rows[0][columnName]);

                if (decrypt)
                {
                    clsEncryption decryptor = new clsEncryption();
                    decryptor.DecryptionText = value;
                    return decryptor.Decrypt();
                }

                return value;
            }
            return string.Empty;
        }
    }
}
