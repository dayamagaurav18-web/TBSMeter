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
          
        }
    }

}