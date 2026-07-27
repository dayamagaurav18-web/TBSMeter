using System;
using System.Collections.Generic;
using System.Web.Services;
using System.Web.Script.Services;
using Bal;

[WebService(Namespace = "http://tempuri.org/")]
[WebServiceBinding(ConformsTo = WsiProfiles.BasicProfile1_1)]
[ScriptService]
public class TBSEnergyMeterDashboard : WebService
{
    public TBSEnergyMeterDashboard()
    {

    }

    [WebMethod]
    [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
    public List<clsPlantLiveEnergyMetrics> PlantLiveEnergyMetrics(int PlantID, string EngeryType,string ReportFilterDate)
    {
        try
        {
                clsPlantLiveEnergyMetricsCollection obj = new clsPlantLiveEnergyMetricsCollection(PlantID, EngeryType,ReportFilterDate);
            return obj.lstPlantLiveEnergyMetrics;
        }
        catch (Exception ex)
        {
            throw ex;
        }
    }

    [WebMethod]
    [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
    public List<clsSolarGenerationChart> GetSolarGenerationChart(int PlantID)
    {
        clsSolarGenerationChartCollection obj = new clsSolarGenerationChartCollection(PlantID);
        return obj.lstSolarChart;
    }


    [WebMethod]
    [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
    public List<clsEnergyMix> GetEnergyMixChart(int PlantID)
    {
        clsEnergyMixCollection obj = new clsEnergyMixCollection(PlantID);
        return obj.lstEnergyMix;
    }


    [WebMethod]
    [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
    public List<clsShiftEnergyConsumption> GetShiftEnergyChart(int PlantID)
    {
        clsShiftEnergyConsumptionCollection obj =
            new clsShiftEnergyConsumptionCollection(PlantID);

        return obj.lstShiftEnergy;
    }

    [WebMethod]
    [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
    public List<clsMachineMonitoring> GetMachineMonitoring(int PlantID)
    {
        clsMachineMonitoringCollection obj =
            new clsMachineMonitoringCollection(PlantID);

        return obj.lstMachines;
    }

    [WebMethod]
    [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
    public clsPowerQualityDashboard GetPowerQualityDashboard(int PlantID)
    {
        clsPowerQualityDashboard obj =
            new clsPowerQualityDashboard(PlantID);

        return obj;
    }


    [WebMethod]
    [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
    public List<clsGetSystemAlerts> GetSystemAlerts(int PlantID)
    {
        GetSystemAlertsCollection obj =
            new GetSystemAlertsCollection(PlantID);

        return obj.lstGetSystemAlerts;
    }


    [WebMethod]
    [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
    public clsExecutiveDashboard ExecutiveDashboardLoad(int PlantID, string EngeryType)
    {
        clsExecutiveDashboard obj = new clsExecutiveDashboard(PlantID, EngeryType);
        return obj;
    }


    [WebMethod]
    [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
    public List<clsGetHeatWaterSystemStatus> GetHeatWaterSystemStatus(int Companyid)
    {
        clsGetHeatWaterSystemStatusCollection obj =
            new clsGetHeatWaterSystemStatusCollection(Companyid);

        return obj.lstHeatWaterSystemStatus;
    }


    [WebMethod]
    [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
    public List<clsGetChilledWaterSystemStatus> GetChilledWaterSystemStatus(int Companyid)
    {
        clsGetChilledWaterSystemStatusCollection obj =
            new clsGetChilledWaterSystemStatusCollection(Companyid);

        return obj.lstChilledWaterSystemStatus;
    }


       [WebMethod]
    [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
    public List<clsGetThermalEnergySummary> GetThermalEnergySummary()
    {
        clsGetThermalEnergySummaryCollection obj =
            new clsGetThermalEnergySummaryCollection();

        return obj.lstGetThermalEnergySummary;
    }



    [WebMethod]
    [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
       public List<clsGetMachineShiftConsumption> GetMachineShiftConsumption()
    {
        clsGetMachineShiftConsumptionCollection obj =
            new clsGetMachineShiftConsumptionCollection();

        return obj.lstMachineShiftConsumption;
    }







    [WebMethod]
    [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
    public List<clsLoadExecutiveDashboardCardInformation> LoadExecutiveDashboardCardInformation(int PlantID, string EnergyType, string ReportFilterDate)
    {
        clsLoadExecutiveDashboardCardInformationCollection obj = new clsLoadExecutiveDashboardCardInformationCollection(PlantID, EnergyType, ReportFilterDate);
        return obj.lstLoadExecutiveDashboardCardInformation;
    }


    [WebMethod]
    [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
    public List<clsExecutiveDashboardMonthlyConsumptionTrend> ExecutiveDashboardMonthlyConsumptionTrend(string FromDate, string ToDate, string Mode)
    {
        clsExecutiveDashboardMonthlyConsumptionTrendCollection obj = new clsExecutiveDashboardMonthlyConsumptionTrendCollection(FromDate, ToDate, Mode);
        return obj.lstExecutiveDashboardMonthlyConsumptionTrend;
    }

    [WebMethod]
    [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
    public List<clsExecutiveDashboardDemandProfile> ExecutiveDashboardDemandProfile(string ReportFilterDate, string CompareMode)
    {
        clsExecutiveDashboardDemandProfileCollection obj = new clsExecutiveDashboardDemandProfileCollection(ReportFilterDate, CompareMode);
        return obj.lstExecutiveDashboardDemandProfile;
    }



    [WebMethod]
    [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
    public List<clsExecutiveDashboardConsumptionOfSystems> ExecutiveDashboardConsumptionOfSystems(string FromDate, string ToDate)
    {
        clsExecutiveDashboardConsumptionOfSystemsCollection obj = new clsExecutiveDashboardConsumptionOfSystemsCollection(FromDate, ToDate);
        return obj.lstExecutiveDashboardConsumptionOfSystems;
    }



    [WebMethod]
    [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
    public List<clsExecutiveDashboardTargetVsActual> ExecutiveDashboardTargetVsActual(string FromDate, string ToDate)
    {
        clsExecutiveDashboardTargetVsActualCollection obj = new clsExecutiveDashboardTargetVsActualCollection(FromDate, ToDate);
        return obj.lstExecutiveDashboardTargetVsActual;
    }


    [WebMethod]
    [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
    public List<clsPeakDemandInformation> PeakDemandInformation(string FromDate, string ToDate)
    {
        clsPeakDemandInformationCollection obj = new clsPeakDemandInformationCollection(FromDate, ToDate);
        return obj.lstPeakDemandInformation;
    }


    [WebMethod]
    [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
    public List<clsPeakDemandInformation> PowerFactorInformation(string FromDate, string ToDate)
    {
        clsPowerFactorInformationCollection obj = new clsPowerFactorInformationCollection(FromDate, ToDate);
        return obj.lstPowerFactorInformation;
    }


    [WebMethod]
    [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
    public List<clsGetHotWaterSystemInformation> HotWaterSystemInformation(string SelectedDate)
    {
        clsGetHotWaterSystemInformationCollection obj = new clsGetHotWaterSystemInformationCollection(SelectedDate);
        return obj.lstGetHotWaterSystemInformation;
    }


    [WebMethod]
    [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
    public List<clsGetChilledWaterSystemInformation> ChilledWaterSystemInformation(string SelectedDate)
    {
        clsGetChilledWaterSystemInformationCollection obj = new clsGetChilledWaterSystemInformationCollection(SelectedDate);
        return obj.lstGetChilledWaterSystemInformation;
    }
    [WebMethod]
    [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
    public List<clsAssetPerformance> AssetPerformance(string SelectedDate)
    {
        clsAssetPerformanceCollection obj = new clsAssetPerformanceCollection(1, SelectedDate);
        return obj.lstAssetPerformance;
    }



    

    
    
}