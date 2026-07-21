using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Reflection;
using Dal;

namespace Bal
{
    public class clsGetThermalEnergySummary
    {
        public string BlockName { get; set; }
        public string BTU { get; set; }
        public string FlowLMin { get; set; }
        public string SupplyTemp { get; set; }
        public string ReturnTemp { get; set; }
        public string DeltaT { get; set; }
        public string Cost { get; set; }
        public string Status { get; set; }
        public string CreatedOn { get; set; }



        public clsGetThermalEnergySummary()
        {
            Initialization();
        }

        public void Initialization()
        {
            try
            {
                BlockName = "";
                BTU = "";
                FlowLMin = "";
                SupplyTemp = "";
                ReturnTemp = "";
                DeltaT = "";
                Cost = "";
                Status = "";
                CreatedOn = "";
            }
            catch (clsException objEx)
            {
                objEx.ErrorPath += "\\" +
                    MethodBase.GetCurrentMethod()
                    .DeclaringType.Name + "." +
                    MethodBase.GetCurrentMethod().Name + "()";

                throw objEx;
            }
            catch (Exception ex)
            {
                clsException objEx =
                    new clsException(
                        ex,
                        TypeOfError.ApplicationError
                    );

                objEx.ErrorPath += "\\" +
                    MethodBase.GetCurrentMethod()
                    .DeclaringType.Name + "." +
                    MethodBase.GetCurrentMethod().Name + "()";

                throw objEx;
            }
        }

        public clsGetThermalEnergySummary(SqlDataReader reader)
        {
            try
            {

                BlockName = SqlDataReaderHelper.GetString(reader, "BlockName");
                BTU = SqlDataReaderHelper.GetString(reader, "BTU");
                FlowLMin = SqlDataReaderHelper.GetString(reader, "FlowLMin");
                SupplyTemp = SqlDataReaderHelper.GetString(reader, "SupplyTemp");
                ReturnTemp = SqlDataReaderHelper.GetString(reader, "ReturnTemp");
                DeltaT = SqlDataReaderHelper.GetString(reader, "DeltaT");
                Cost = SqlDataReaderHelper.GetString(reader, "Cost");
                Status = SqlDataReaderHelper.GetString(reader, "Status");
                CreatedOn = SqlDataReaderHelper.GetString(reader, "CreatedOn");
            }
            catch (clsException objEx)
            {
                objEx.ErrorPath += "\\" +
                    MethodBase.GetCurrentMethod()
                    .DeclaringType.Name + "." +
                    MethodBase.GetCurrentMethod().Name + "()";

                throw objEx;
            }
            catch (Exception ex)
            {
                clsException objEx =
                    new clsException(
                        ex,
                        TypeOfError.ApplicationError
                    );

                objEx.ErrorPath += "\\" +
                    MethodBase.GetCurrentMethod()
                    .DeclaringType.Name + "." +
                    MethodBase.GetCurrentMethod().Name + "()";

                throw objEx;
            }
        }
    }

    public class clsGetThermalEnergySummaryCollection
    {
        public List<clsGetThermalEnergySummary> lstGetThermalEnergySummary = new List<clsGetThermalEnergySummary>();

        public clsGetThermalEnergySummaryCollection()
        {
            lstGetThermalEnergySummary = new List<clsGetThermalEnergySummary>();

            try
            {
                using (SqlCommand cmd = new SqlCommand("sp_GetThermalEnergySummary"))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    using (SqlDataReader reader = clsDAL.GetDataReader(cmd))
                    {
                        while (reader.Read())
                        {
                            lstGetThermalEnergySummary.Add(new clsGetThermalEnergySummary(reader));
                        }
                    }
                }
            }
            catch (clsException objEx)
            {
                objEx.ErrorPath += "\\" +
                    MethodBase.GetCurrentMethod()
                    .DeclaringType.Name + "." +
                    MethodBase.GetCurrentMethod().Name + "()";

                throw objEx;
            }
            catch (Exception ex)
            {
                clsException objEx =
                    new clsException(
                        ex,
                        TypeOfError.ApplicationError
                    );

                objEx.ErrorPath += "\\" +
                    MethodBase.GetCurrentMethod()
                    .DeclaringType.Name + "." +
                    MethodBase.GetCurrentMethod().Name + "()";

                throw objEx;
            }
        }
    }
}