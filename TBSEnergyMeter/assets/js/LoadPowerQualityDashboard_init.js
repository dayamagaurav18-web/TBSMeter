/* =========================================================
   POWER QUALITY DASHBOARD
========================================================= */

var LoadPowerQualityDashboard = (function () {

    let voltageChartInstance = null;
    let pfChartInstance = null;

    /* =========================================================
       CHART COLORS
    ========================================================= */

    const COLORS = {
        red: '#ef4444',
        orange: '#f59e0b',
        accent: '#10b981',
        blue: '#2563eb',
        grid: 'rgba(148,163,184,0.10)',
        text: '#012778'
    };

    /* =========================================================
       COMMON CHART FUNCTION
    ========================================================= */

    function mkChart(id, config, oldChart) {

        const ctx = document.getElementById(id);

        if (!ctx) {
            console.error('Canvas not found : ' + id);
            return null;
        }

        if (oldChart) {
            oldChart.destroy();
        }

        return new Chart(ctx, {

            ...config,

            options: {

                responsive: true,
                maintainAspectRatio: false,

                interaction: {
                    mode: 'index',
                    intersect: false
                },

                plugins: {

                    legend: {
                        display: true,
                        labels: {
                            color: COLORS.text
                        }
                    }

                },

                scales: {

                    x: {
                        ticks: {
                            color: COLORS.text
                        },
                        grid: {
                            color: COLORS.grid
                        }
                    },

                    y: {
                        ticks: {
                            color: COLORS.text
                        },
                        grid: {
                            color: COLORS.grid
                        }
                    }

                }

            }

        });

    }

    /* =========================================================
       LOAD DASHBOARD
    ========================================================= */

    function loadDashboard(PlantID) {

        $.ajax({

            type: "POST",

            url: "TBSEnergyMeterDashboard.asmx/GetPowerQualityDashboard",

            data: JSON.stringify({
                PlantID: PlantID
            }),

            contentType: "application/json; charset=utf-8",

            dataType: "json",

            success: function (response) {

                var data = response.d;

                /* =========================================================
                   KPI VALUES
                ========================================================= */

                $("#lblVoltage").text(data.Voltage || 0);

                $("#lblCurrent").text(data.Current || 0);

                $("#lblFrequency").text(data.Frequency || 0);

                $("#lblPowerFactor").text(data.PowerFactor || 0);

                $("#lblActiveKW").text(data.ActiveKW || 0);

                $("#lblKVAR").text(data.KVAR || 0);

                $("#lblKVA").text(data.KVA || 0);

                /* =========================================================
                   VOLTAGE TREND CHART
                ========================================================= */

                let voltageLabels = [];

                let rPhase = [];
                let yPhase = [];
                let bPhase = [];

                if (data.lstVoltageTrend != null) {

                    $.each(data.lstVoltageTrend, function (i, item) {

                        voltageLabels.push(item.ReadingTime);

                        rPhase.push(item.RPhase);

                        yPhase.push(item.YPhase);

                        bPhase.push(item.BPhase);

                    });

                }

                voltageChartInstance = mkChart(
                    'voltageChart',
                    {
                        type: 'line',

                        data: {

                            labels: voltageLabels,

                            datasets: [

                                {
                                    label: 'R Phase',
                                    data: rPhase,
                                    borderColor: COLORS.red,
                                    backgroundColor: 'transparent',
                                    borderWidth: 3,
                                    tension: 0.4,
                                    pointRadius: 2
                                },

                                {
                                    label: 'Y Phase',
                                    data: yPhase,
                                    borderColor: COLORS.orange,
                                    backgroundColor: 'transparent',
                                    borderWidth: 3,
                                    tension: 0.4,
                                    pointRadius: 2
                                },

                                {
                                    label: 'B Phase',
                                    data: bPhase,
                                    borderColor: COLORS.accent,
                                    backgroundColor: 'transparent',
                                    borderWidth: 3,
                                    tension: 0.4,
                                    pointRadius: 2
                                }

                            ]

                        }

                    },
                    voltageChartInstance
                );

                /* =========================================================
                   POWER FACTOR TREND
                ========================================================= */

                let pfLabels = [];
                let pfData = [];

                if (data.lstPowerFactorTrend != null) {

                    $.each(data.lstPowerFactorTrend, function (i, item) {

                        pfLabels.push(item.ReadingTime);

                        pfData.push(item.PowerFactor);

                    });

                }

                pfChartInstance = mkChart(
                    'pfChart',
                    {
                        type: 'line',

                        data: {

                            labels: pfLabels,

                            datasets: [

                                {
                                    label: 'Power Factor',
                                    data: pfData,
                                    borderColor: COLORS.blue,
                                    backgroundColor: 'rgba(37,99,235,0.10)',
                                    fill: true,
                                    borderWidth: 3,
                                    tension: 0.4,
                                    pointRadius: 2
                                }

                            ]

                        }

                    },
                    pfChartInstance
                );

            },

            error: function (xhr, status, error) {

                console.error("Dashboard Load Error");

                console.error(error);

            }

        });

    }

    /* =========================================================
       PUBLIC METHODS
    ========================================================= */

    return {

        init: function (PlantID) {

            loadDashboard(PlantID);

        },

        reload: function (PlantID) {

            loadDashboard(PlantID);

        }

    };

})();