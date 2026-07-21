using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Reflection;
using Dal;

namespace Bal
{
    public class clsGetMachineShiftConsumption
    {

        public string MachineID { get; set; }
        public string MachineType { get; set; }
        public string ShiftA_kWh { get; set; }
        public string ShiftB_kWh { get; set; }
        public string ShiftC_kWh { get; set; }
        public string Total_kWh { get; set; }
        public string Status { get; set; }
        public string CreatedOn { get; set; }

        public clsGetMachineShiftConsumption()
        {
            Initialization();
        }

        public void Initialization()
        {
            try
            {
                MachineID = "";
                MachineType = "";
                ShiftA_kWh = "";
                ShiftB_kWh = "";
                ShiftC_kWh = "";
                Total_kWh = "";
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

        public clsGetMachineShiftConsumption(SqlDataReader reader)
        {
            try
            {
                MachineID = SqlDataReaderHelper.GetString(reader, "MachineID");
                MachineType = SqlDataReaderHelper.GetString(reader, "MachineType");
                ShiftA_kWh = SqlDataReaderHelper.GetString(reader, "ShiftA_kWh");
                ShiftB_kWh = SqlDataReaderHelper.GetString(reader, "ShiftB_kWh");
                ShiftC_kWh = SqlDataReaderHelper.GetString(reader, "ShiftC_kWh");
                Total_kWh = SqlDataReaderHelper.GetString(reader, "Total_kWh");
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

    public class clsGetMachineShiftConsumptionCollection
    {
        public List<clsGetMachineShiftConsumption> lstMachineShiftConsumption = new List<clsGetMachineShiftConsumption>();

        public clsGetMachineShiftConsumptionCollection()
        {
            lstMachineShiftConsumption = new List<clsGetMachineShiftConsumption>();

            try
            {
                using (SqlCommand cmd = new SqlCommand("sp_GetMachineShiftConsumption"))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    using (SqlDataReader reader = clsDAL.GetDataReader(cmd))
                    {
                        while (reader.Read())
                        {
                            lstMachineShiftConsumption.Add(new clsGetMachineShiftConsumption(reader));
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