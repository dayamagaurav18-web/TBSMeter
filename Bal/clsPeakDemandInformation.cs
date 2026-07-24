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
    public class clsPeakDemandInformation
    {
        public string PeakDemandKW { get; set; }
        public string PeakDemandTime { get; set; }
        public string PowerFactor { get; set; }





        public clsPeakDemandInformation()
        {
            Initialization();
        }

        public void Initialization() //initialization  
        {
            try
            {
                PeakDemandKW = "";
                PeakDemandTime = "";
                PowerFactor = "";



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

        public clsPeakDemandInformation(SqlDataReader reader)
        {
            try
            {
                PeakDemandKW = SqlDataReaderHelper.GetString(reader, "PeakDemandKW");
                PeakDemandTime = SqlDataReaderHelper.GetString(reader, "PeakDemandTime");
                PowerFactor = SqlDataReaderHelper.GetString(reader, "PowerFactor");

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

    public class clsPeakDemandInformationCollection
    {
        public List<clsPeakDemandInformation> lstPeakDemandInformation = new List<clsPeakDemandInformation>();
        public clsPeakDemandInformationCollection(string FormDate, string ToDate)
        {
            lstPeakDemandInformation = new System.Collections.Generic.List<clsPeakDemandInformation>();
            try
            {
                using (SqlCommand cmd = new SqlCommand("sp_GetPeakDemandInformation"))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@FromDate", FormDate);
                    cmd.Parameters.AddWithValue("@ToDate", ToDate);
                    using (SqlDataReader reader = clsDAL.GetDataReader(cmd))
                    {
                        while (reader.Read())
                        {
                            lstPeakDemandInformation.Add(new clsPeakDemandInformation(reader));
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



    public class clsPowerFactorInformationCollection
    {
        public List<clsPeakDemandInformation> lstPowerFactorInformation = new List<clsPeakDemandInformation>();
        public clsPowerFactorInformationCollection(string FromDate, string ToDate)
        {
            lstPowerFactorInformation = new System.Collections.Generic.List<clsPeakDemandInformation>();
            try
            {
                using (SqlCommand cmd = new SqlCommand("sp_GetPowerFactorInformation"))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@FromDate", FromDate);
                    cmd.Parameters.AddWithValue("@ToDate", ToDate);
                    using (SqlDataReader reader = clsDAL.GetDataReader(cmd))
                    {
                        while (reader.Read())
                        {
                            lstPowerFactorInformation.Add(new clsPeakDemandInformation(reader));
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