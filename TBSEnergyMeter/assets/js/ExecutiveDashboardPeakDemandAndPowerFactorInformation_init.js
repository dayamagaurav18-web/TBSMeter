var ExecutiveDashboardPeakDemandAndPowerFactorInformation = (function () {

    var peakGauge = null;
    var pfGauge = null;

    var dashboardData = {
        PeakDemand: 0,
        PowerFactor: 0
    };

    // ==========================================
    // LOAD PEAK DEMAND
    // ==========================================
    function loadPeakDemandInformation(FromDate, ToDate) {

        $.ajax({
            type: "POST",
            url: "TBSEnergyMeterDashboard.asmx/PeakDemandInformation",
            data: JSON.stringify({ FromDate: FromDate, ToDate: ToDate }),
            contentType: "application/json; charset=utf-8",
            dataType: "json",

            success: function (response) {

                var data = response.d;

                if (typeof data === "string") {
                    data = JSON.parse(data);
                }

                console.log("PeakDemand Response :", data);

                if ($.isArray(data) && data.length > 0) {

                    dashboardData.PeakDemand = Number(
                        data[0].PeakDemandKW ||
                        data[0].PeakDemand ||
                        0
                    );
                }
                else {

                    dashboardData.PeakDemand = Number(
                        data.PeakDemandKW ||
                        data.PeakDemand ||
                        0
                    );
                }

                renderPeakGauge();
            },

            error: function (xhr) {
                console.log(xhr.responseText);
            }
        });
    }

    // ==========================================
    // LOAD POWER FACTOR
    // ==========================================
    function loadPowerFactorInformation(FromDate, ToDate) {
        $.ajax({
            type: "POST",
            url: "TBSEnergyMeterDashboard.asmx/PowerFactorInformation",
            data: JSON.stringify({ FromDate: FromDate, ToDate: ToDate }),
            contentType: "application/json; charset=utf-8",
            dataType: "json",
            success: function (response) {
                var data = typeof response.d === "string" ? JSON.parse(response.d) : response.d;

                // Assuming your API returns: { PowerFactor: 0.9816, Time: "16:20:00" }
                // Adjust property names (e.g., .Time or .RecordedAt) to match your DB model
                var item = $.isArray(data) ? data[0] : data;

                dashboardData.PowerFactor = Number(item.PowerFactor || 0);
                dashboardData.PowerFactorTime = item.Time || "N/A";

                renderPowerFactorGauge();
            }
        });
    }

    // ==========================================
    // PEAK DEMAND GAUGE
    // ==========================================
    function renderPeakGauge() {

        if (peakGauge) {
            peakGauge.destroy();
        }

        var value = dashboardData.PeakDemand;

        var maxValue = value > 0
            ? Math.ceil(value * 1.10)
            : 100;

        peakGauge = createGauge(
            "peakDemandGauge",
            "",
            0,
            maxValue,
            value,
            "kW",
            "peak"
        );
    }

    // ==========================================
    // POWER FACTOR GAUGE
    // ==========================================
    function renderPowerFactorGauge() {
        if (pfGauge) pfGauge.destroy();

        pfGauge = Highcharts.chart("powerFactorGauge", {
            chart: { type: "gauge", backgroundColor: "transparent", width: 450, height: 280 },
            title: { text: "" },

            // 1. ENABLE TOOLTIP
            tooltip: {
                enabled: true,
                useHTML: true,
                formatter: function () {
                    return '<div style="padding:8px;">' +
                           '<b>Time:</b> ' + this.point.time + '<br/>' +
                           '<b>Value:</b> ' + this.y.toFixed(4) +
                           '</div>';
                }
            },

            pane: { startAngle: -90, endAngle: 89.9, center: ["50%", "82%"], size: "105%" },
            yAxis: {
                min: 0, max: 1,
                plotBands: [
                    { from: 0, to: 0.80, color: "#ef4444", thickness: 16 },
                    { from: 0.80, to: 0.95, color: "#f59e0b", thickness: 16 },
                    { from: 0.95, to: 1, color: "#10b981", thickness: 16 }
                ]
            },

            // 2. PASS TIME INTO THE DATA SERIES
            series: [{
                data: [{
                    y: dashboardData.PowerFactor,
                    time: dashboardData.PowerFactorTime
                }],
                dataLabels: {
                    useHTML: true,
                    y: 40,
                    formatter: function () {
                        return '<div style="text-align:center;color:#172033;font-size:28px;font-weight:800;">' +
                               this.y.toFixed(4) +
                               '<span style="font-size:14px;color:#94a3b8;"> PF</span></div>';
                    }
                }
            }],
            credits: { enabled: false }
        });
    }

    // ==========================================
    // CREATE GAUGE
    // ==========================================
    function createGauge(
        elementId,
        title,
        min,
        max,
        value,
        unit,
        type,
        width,
        height
    ) {

        width = width || 450;
        height = height || 280;

        var plotBands = [];

        if (type === "peak") {

            plotBands = [
                {
                    from: 0,
                    to: max * 0.60,
                    color: "#10b981",
                    thickness: 16
                },
                {
                    from: max * 0.60,
                    to: max * 0.85,
                    color: "#f59e0b",
                    thickness: 16
                },
                {
                    from: max * 0.85,
                    to: max,
                    color: "#ef4444",
                    thickness: 16
                }
            ];
        }
        else {

            plotBands = [
                {
                    from: 0,
                    to: 0.80,
                    color: "#ef4444",
                    thickness: 16
                },
                {
                    from: 0.80,
                    to: 0.95,
                    color: "#f59e0b",
                    thickness: 16
                },
                {
                    from: 0.95,
                    to: 1,
                    color: "#10b981",
                    thickness: 16
                }
            ];
        }

        return Highcharts.chart(elementId, {

            chart: {
                type: "gauge",
                backgroundColor: "transparent",
                width: width,
                height: height,
                spacing: [10, 10, 10, 10]
            },

            title: {
                text: title,
                align: "left",
                x: 5,
                y: 15,
                style: {
                    color: "#012778",
                    fontSize: "18px",
                    fontWeight: "700",
                    fontFamily: "system-ui, sans-serif"
                }
            },

            pane: {
                startAngle: -90,
                endAngle: 89.9,
                background: null,
                center: ["50%", "82%"],
                size: "105%"
            },

            yAxis: {
                min: min,
                max: max,

                tickPixelInterval: 45,
                tickPosition: "inside",
                tickLength: 6,
                tickWidth: 2,
                tickColor: "#012778",
                minorTickLength: 0,

                labels: {
                    distance: -26,
                    style: {
                        fontSize: "11px",
                        color: "#012778",
                        fontWeight: "600"
                    }
                },

                lineWidth: 0,
                plotBands: plotBands
            },

            series: [{
                name: title,
                data: [value],

                dataLabels: {

                    borderWidth: 0,
                    useHTML: true,
                    y: 40,

                    formatter: function () {

                        return (
                            '<div style="text-align:center;color:#172033;font-size:28px;font-weight:800;font-family:system-ui;">' +
                            Number(this.y).toLocaleString('en-IN') +
                            '<span style="font-size:14px;font-weight:500;color:#94a3b8;margin-left:4px;"> ' +
                            unit +
                            '</span>' +
                            '</div>'
                        );
                    }
                },

                dial: {
                    radius: "85%",
                    backgroundColor: "#1e293b",
                    baseWidth: 4,
                    topWidth: 1,
                    baseLength: "0%",
                    rearLength: "0%"
                },

                pivot: {
                    radius: 6,
                    backgroundColor: "#1e293b",
                    borderWidth: 3,
                    borderColor: "#ffffff"
                }
            }],

            credits: {
                enabled: false
            }
        });
    }

    // ==========================================
    // INIT
    // ==========================================
    function init(FromDate, ToDate) {

        loadPeakDemandInformation(FromDate, ToDate);
        loadPowerFactorInformation(FromDate, ToDate);
    }

    return {
        init: init
    };

})();