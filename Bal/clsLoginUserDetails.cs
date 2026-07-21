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
    public class clsLoginUserDetails
    {
        public int UserID { get; set; }
        public int UserTypeID { get; set; }
        public int DistrictID { get; set; }
        public int TalukaID { get; set; }
        public int FinancialYearID { get; set; }
        public string CompanyName { get; set; }
        public string CompanyAddress { get; set; }
        public string CompanyEmailID { get; set; }
        public string MobileNo { get; set; }
        public string UserTypeName { get; set; }
        public int CompanyID { get; set; }
        public string CompanyRegistrationNo { get; set; }
        public string UserName { get; set; }
        public string CompanyRegistrationDate { get; set; }
        public string FinancialYearName { get; set; }
        public string CompanyLogo { get; set; }
        public string ProfileImage { get; set; }
        public string CompanyContactNo { get; set; }
        public string UserProfileImage { get; set; }

        public clsLoginUserDetails()
        {
            Initialization();
        }

        public void Initialization() //initialization  
        {
            try
            {
                UserID = 0;
                UserTypeID = 0;
                DistrictID = 0;
                TalukaID = 0;
                FinancialYearID = 0;
                CompanyName = "";
                CompanyAddress = "";
                CompanyEmailID = "";
                MobileNo = "";
                UserTypeName = "";
                CompanyID = 0;
                CompanyRegistrationNo = "";
                UserName = "";
                CompanyRegistrationDate = "";
                FinancialYearName = "";
                CompanyLogo = "";
                ProfileImage = "";
                CompanyContactNo = "";
                UserProfileImage = "";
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
                throw objEx;  //ErrorLog.LogErrorMessage(objEx);
            }
        }

        public clsLoginUserDetails(SqlDataReader reader)
        {
            try
            {
                UserID = SqlDataReaderHelper.GetInt(reader, "UserID");
                UserTypeID = SqlDataReaderHelper.GetInt(reader, "UserTypeID");
                UserTypeName = SqlDataReaderHelper.GetString(reader, "UserTypeName");
                UserName = SqlDataReaderHelper.GetString(reader, "UserName");
                ProfileImage = SqlDataReaderHelper.GetString(reader, "ProfileImage");
                FinancialYearID = SqlDataReaderHelper.GetInt(reader, "FinancialYearID");
                CompanyName = SqlDataReaderHelper.GetString(reader, "CompanyName");
                CompanyAddress = SqlDataReaderHelper.GetString(reader, "CompanyAddress");
                CompanyEmailID = SqlDataReaderHelper.GetString(reader, "CompanyEmailID");

                CompanyID = SqlDataReaderHelper.GetInt(reader, "CompanyID");
                CompanyRegistrationNo = SqlDataReaderHelper.GetString(reader, "CompanyRegistrationNo");
                CompanyRegistrationDate = SqlDataReaderHelper.GetString(reader, "CompanyRegistrationDate");
                FinancialYearName = SqlDataReaderHelper.GetString(reader, "FinancialYearName");
                CompanyLogo = SqlDataReaderHelper.GetString(reader, "CompanyLogo");
                CompanyContactNo = SqlDataReaderHelper.GetString(reader, "CompanyContactNo");
                UserProfileImage = SqlDataReaderHelper.GetString(reader, "UserProfileImage");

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
                throw objEx;  //ErrorLog.LogErrorMessage(objEx);
            }
        }
    }

    public class clsLoginUserDetailsCollection
    {
        public List<clsLoginUserDetails> lstLoginUserDetails = new List<clsLoginUserDetails>();
        public clsLoginUserDetailsCollection(string UserID, string Password)
        {
            lstLoginUserDetails = new System.Collections.Generic.List<clsLoginUserDetails>();
            try
            {
                using (SqlCommand cmd = new SqlCommand("sp_GetLoginUserDetails"))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@UserID", UserID);
                    cmd.Parameters.AddWithValue("@Password", Password);

                    using (SqlDataReader reader = clsDAL.GetDataReader(cmd))
                    {
                        while (reader.Read())
                        {
                            lstLoginUserDetails.Add(new clsLoginUserDetails(reader));
                        }
                    }
                }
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
                throw objEx;  //ErrorLog.LogErrorMessage(objEx);
            }
        }
    }
}