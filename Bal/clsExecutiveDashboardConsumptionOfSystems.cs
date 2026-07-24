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
    public class clsExecutiveDashboardConsumptionOfSystems
    {
        public string DepartmentName { get; set; }
        public double EnergyValue { get; set; }


        public clsExecutiveDashboardConsumptionOfSystems()
        {
            Initialization();
        }

        public void Initialization() //initialization  
        {
            try
            {
                DepartmentName = "";
                EnergyValue = 0;
           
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

        public clsExecutiveDashboardConsumptionOfSystems(SqlDataReader reader)
        {
            try
            {
                DepartmentName = SqlDataReaderHelper.GetString(reader, "DepartmentName");
                EnergyValue = SqlDataReaderHelper.GetDouble(reader, "EnergyValue");
              	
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

    public class clsExecutiveDashboardConsumptionOfSystemsCollection
    {
        public List<clsExecutiveDashboardConsumptionOfSystems> lstExecutiveDashboardConsumptionOfSystems = new List<clsExecutiveDashboardConsumptionOfSystems>();
        public clsExecutiveDashboardConsumptionOfSystemsCollection(string FromDate, string ToDate)
        {
            lstExecutiveDashboardConsumptionOfSystems = new List<clsExecutiveDashboardConsumptionOfSystems>();
            try
            {
                DateTime fromDate;
                DateTime toDate;

                if (!DateTime.TryParseExact(FromDate, "yyyy-MM-dd", System.Globalization.CultureInfo.InvariantCulture,
                    System.Globalization.DateTimeStyles.None, out fromDate) ||
                    !DateTime.TryParseExact(ToDate, "yyyy-MM-dd", System.Globalization.CultureInfo.InvariantCulture,
                    System.Globalization.DateTimeStyles.None, out toDate) ||
                    fromDate > toDate)
                {
                    return;
                }

                using (SqlCommand cmd = new SqlCommand("sp_GetExecutiveDashboardConsumptionOfSystems"))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.CommandTimeout = 120;
                    cmd.Parameters.Add("@FromDate", SqlDbType.Date).Value = fromDate.Date;
                    cmd.Parameters.Add("@ToDate", SqlDbType.Date).Value = toDate.Date;

                    using (SqlDataReader reader = clsDAL.GetDataReader(cmd, false))
                    {
                        while (reader.Read())
                        {
                            lstExecutiveDashboardConsumptionOfSystems.Add(
                                new clsExecutiveDashboardConsumptionOfSystems(reader));
                        }
                    }
                }
            }
            catch (clsException objEx)
            {
                objEx.ErrorPath += "\\" + MethodBase.GetCurrentMethod().DeclaringType.Name + "." + MethodBase.GetCurrentMethod().Name + "()";
                throw objEx;
            }
            catch (Exception ex)
            {
                clsException objEx = new clsException(ex, TypeOfError.ApplicationError);
                objEx.ErrorPath += "\\" + MethodBase.GetCurrentMethod().DeclaringType.Name + "." + MethodBase.GetCurrentMethod().Name + "()";
                throw objEx;
            }
        }
    }

}