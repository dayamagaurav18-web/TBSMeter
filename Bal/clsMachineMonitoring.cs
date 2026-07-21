using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Reflection;
using Dal;

namespace Bal
{
    public class clsMachineMonitoring
    {
        public int MachineID { get; set; }
        public int PlantID { get; set; }
        public string MachineName { get; set; }
        public string DepartmentName { get; set; }
        public string Status { get; set; }
        public double ActiveLoadKW { get; set; }
        public double Utilization { get; set; }
        public double Temperature { get; set; }
        public double? Health { get; set; }

        public clsMachineMonitoring()
        {
            Initialization();
        }

        public void Initialization()
        {
            try
            {
                MachineID = 0;
                PlantID = 0;
                MachineName = "";
                DepartmentName = "";
                Status = "";
                ActiveLoadKW = 0;
                Utilization = 0;
                Temperature = 0;
                Health = 0;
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

        public clsMachineMonitoring(SqlDataReader reader)
        {
            try
            {
                MachineID = SqlDataReaderHelper.GetInt(reader, "MachineID");
                PlantID = SqlDataReaderHelper.GetInt(reader, "PlantID");
                MachineName = SqlDataReaderHelper.GetString(reader, "MachineName");
                DepartmentName = SqlDataReaderHelper.GetString(reader, "DepartmentName");
                Status = SqlDataReaderHelper.GetString(reader, "Status");
                ActiveLoadKW = SqlDataReaderHelper.GetDouble(reader, "ActiveLoadKW");
                Utilization = SqlDataReaderHelper.GetDouble(reader, "Utilization");
                Temperature = SqlDataReaderHelper.GetDouble(reader, "Temperature");
                Health = SqlDataReaderHelper.GetDouble(reader, "Health");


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

    public class clsMachineMonitoringCollection
    {
        public List<clsMachineMonitoring> lstMachines = new List<clsMachineMonitoring>();

        public clsMachineMonitoringCollection(int PlantID)
        {
            try
            {
                using (SqlCommand cmd = new SqlCommand("USP_GetMachineMonitoring"))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@PlantID", PlantID);

                    using (SqlDataReader reader = Dal.clsDAL.GetDataReader(cmd))
                    {
                        while (reader.Read())
                        {
                            lstMachines.Add(new clsMachineMonitoring(reader));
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