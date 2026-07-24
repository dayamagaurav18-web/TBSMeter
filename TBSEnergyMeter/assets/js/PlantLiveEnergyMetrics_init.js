var PlantLiveEnergyMetrics = (function () {

    // Tracks the in-flight request so a fast run of date changes aborts the
    // stale one instead of leaving it to complete later and stomp a newer
    // response (and instead of leaving it running server-side for nothing).
    var pendingRequest = null;

    function getMetricValue(value) {
        var numberValue = Number(value);
        return isFinite(numberValue) ? numberValue : 0;
    }

    var initPlantLiveEnergyMetrics = function (PlantID, EnergyType,ReportFilterDate) {

        var container = $('#kpiStrip');
        var normalizedEnergyType = String(EnergyType || 'energy').toLowerCase();

        // Apply a full-width, flexible flexbox layout to the parent container
        container.css({
            'display': 'flex',
            'flex-wrap': 'wrap',
            'width': '100%',
            'gap': '15px',
            'justify-content': 'space-between'
        });

        if (pendingRequest) {
            pendingRequest.abort();
        }

        var thisRequest = $.ajax({
            type: "POST",
            url: "TBSEnergyMeterDashboard.asmx/PlantLiveEnergyMetrics",
            data: JSON.stringify({
                PlantID: PlantID,
                EngeryType: EnergyType,
                ReportFilterDate:ReportFilterDate
            }),
            contentType: "application/json; charset=utf-8",
            dataType: "json",
           success: function (response) {

    if (!response.d || response.d.length === 0 || !response.d[0]) {
        console.warn("Plant live energy metrics returned no data; retaining the last displayed values.");
        return;
    }

    var item = response.d[0];

    // =========================================
    // DISPLAY VALUES
    // =========================================
    var demandValue = '';
    var todayValue = '';
    var monthlyValue = '';
    var pfValue = '';
    var peakValue = '';
    var co2Value = '';

    // ENERGY
    if (normalizedEnergyType == 'energy') {

        demandValue =
            getMetricValue(item.RealTimeDemandKW).toLocaleString('en-IN') + " Watt";

        todayValue =
            getMetricValue(item.TodayConsumptionKWH).toLocaleString('en-IN') + " mWh";

        monthlyValue =
            getMetricValue(item.MonthlyConsumptionMWH).toLocaleString('en-IN') + " mWh";

        pfValue =
            getMetricValue(item.PowerFactor).toLocaleString('en-IN');

        peakValue =
            getMetricValue(item.PeakDemandKW).toLocaleString('en-IN') + " Watt";

        co2Value =
            getMetricValue(item.CO2Reduction).toLocaleString('en-IN') + " tonn";
    }

    // KVAH
    else if (normalizedEnergyType == 'kvah') {

        demandValue =
            getMetricValue(item.RealTimeDemandKW).toLocaleString('en-IN');

        todayValue =
            getMetricValue(item.TodayConsumptionKWH).toLocaleString('en-IN') + " KVAH";

        monthlyValue =
            getMetricValue(item.MonthlyConsumptionMWH).toLocaleString('en-IN') + " KVAH";

        pfValue =
            getMetricValue(item.PowerFactor).toLocaleString('en-IN');

        peakValue =
            getMetricValue(item.PeakDemandKW).toLocaleString('en-IN');

        co2Value =
            getMetricValue(item.CO2Reduction).toLocaleString('en-IN');
    }

    // COST
    else if (normalizedEnergyType == 'cost') {

        demandValue =
            "₹ " +
            getMetricValue(item.RealTimeDemandKW).toLocaleString('en-IN') +
            "/hr";

        todayValue =
            "₹ " +
            getMetricValue(item.TodayConsumptionKWH).toLocaleString('en-IN');

        monthlyValue =
            "₹ " +
            getMetricValue(item.MonthlyConsumptionMWH).toLocaleString('en-IN') +
            " L";

        pfValue =
            "₹ " +
            getMetricValue(item.PowerFactor).toLocaleString('en-IN');

        peakValue =
            "₹ " +
            getMetricValue(item.PeakDemandKW).toLocaleString('en-IN');

        co2Value =
            "₹ " +
            getMetricValue(item.CO2Reduction).toLocaleString('en-IN');
    }

    var html = '';

    // =========================================
    // CARD 1
    // =========================================
    html += `
    <div class="kpi-mini blue" style="flex:1 1 calc(16.66% - 15px); min-width:180px;">
        <div class="kpi-mini-icon blue">
            <i class="fas fa-bolt"></i>
        </div>
        <div>
            <div class="kpi-mini-label">Real-Time Demand</div>
            <div class="kpi-mini-value mono">${demandValue}</div>
        </div>
    </div>`;

    // =========================================
    // CARD 2
    // =========================================
    html += `
    <div class="kpi-mini green" style="flex:1 1 calc(16.66% - 15px); min-width:180px;">
        <div class="kpi-mini-icon green">
            <i class="fas fa-chart-area"></i>
        </div>
        <div>
            <div class="kpi-mini-label">Today's Consumption</div>
            <div class="kpi-mini-value mono">${todayValue}</div>
        </div>
    </div>`;

    // =========================================
    // CARD 3
    // =========================================
    html += `
    <div class="kpi-mini blue" style="flex:1 1 calc(16.66% - 15px); min-width:180px;">
        <div class="kpi-mini-icon blue">
            <i class="fas fa-calendar"></i>
        </div>
        <div>
            <div class="kpi-mini-label">Monthly Consumption</div>
            <div class="kpi-mini-value mono">${monthlyValue}</div>
        </div>
    </div>`;

    // =========================================
    // CARD 4
    // =========================================
    html += `
    <div class="kpi-mini green"
         onclick="window.location.href='PowerQuality.aspx';"
         style="flex:1 1 calc(16.66% - 15px); min-width:180px; cursor:pointer;">

        <div class="kpi-mini-icon green">
            <i class="fas fa-tachometer-alt"></i>
        </div>

        <div>
            <div class="kpi-mini-label">Power Factor</div>
            <div class="kpi-mini-value mono">${pfValue}</div>
        </div>
    </div>`;

    // =========================================
    // CARD 5
    // =========================================
    html += `
    <div class="kpi-mini red" style="flex:1 1 calc(16.66% - 15px); min-width:180px;">
        <div class="kpi-mini-icon red">
            <i class="fas fa-fire"></i>
        </div>
        <div>
            <div class="kpi-mini-label">Peak Demand</div>
            <div class="kpi-mini-value mono">${peakValue}</div>
        </div>
    </div>`;

    // =========================================
    // CARD 6
    // =========================================
    html += `
    <div class="kpi-mini green" style="flex:1 1 calc(16.66% - 15px); min-width:180px;">
        <div class="kpi-mini-icon green">
            <i class="fas fa-leaf"></i>
        </div>
        <div>
            <div class="kpi-mini-label">CO₂ Reduction</div>
            <div class="kpi-mini-value mono">${co2Value}</div>
        </div>
    </div>`;

    container.html(html);
},
            error: function (xhr, status, error) {
                if (status === "abort") {
                    return;
                }
                console.error("XHR:", xhr, "Status:", status, "Error:", error);
            },

            complete: function () {
                if (pendingRequest === thisRequest) {
                    pendingRequest = null;
                }
            }
        });

        pendingRequest = thisRequest;
    };

    return {
        // Updated initialization signature to receive EnergyType cleanly
        init: function (PlantID, EnergyType,ReportFilterDate) {
            initPlantLiveEnergyMetrics(PlantID, EnergyType,ReportFilterDate);
        }
    };

})();