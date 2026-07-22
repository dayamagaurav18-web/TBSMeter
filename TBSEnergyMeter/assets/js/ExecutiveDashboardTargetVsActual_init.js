var ExecutiveDashboardTargetVsActual = (function () {

    var targetVsActualChart = null;

    function formatNumber(value) {
        return Number(value || 0).toLocaleString('en-IN', {
            maximumFractionDigits: 2,
            minimumFractionDigits: 0
        });
    }

    // ==========================================
    // LOAD DATA
    // ==========================================
    var loadExecutiveDashboardTargetVsActual = function (FromDate, ToDate) {

        $.ajax({
            type: "POST",
            url: "TBSEnergyMeterDashboard.asmx/ExecutiveDashboardTargetVsActual",
            data: JSON.stringify({ FromDate: FromDate, ToDate: ToDate }),
            contentType: "application/json; charset=utf-8",
            dataType: "json",

            success: function (response) {

                var data = response.d;

                if (typeof data === "string") {
                    data = JSON.parse(data);
                }

                bindTargetVsActual(data);
            },

            error: function (xhr) {
                console.log(xhr.responseText);
            }
        });
    };

    // ==========================================
    // BIND CHART
    // ==========================================
    function bindTargetVsActual(list) {

        if (!list || list.length === 0)
            return;

        var labels = [];
        var actualData = [];
        var targetData = [];

        $.each(list, function (i, item) {

            labels.push(item.MonthName);

            actualData.push(
                parseFloat(item.ActualValue || 0)
            );

            targetData.push(
                parseFloat(item.TargetValue || 0)
            );
        });

        var canvas = document.getElementById("targetVsActualChart");

        if (!canvas)
            return;

        if (targetVsActualChart &&
            typeof targetVsActualChart.destroy === "function") {

            targetVsActualChart.destroy();
        }

        targetVsActualChart = new Chart(canvas, {

            type: 'bar',

            data: {
                labels: labels,

                datasets: [
                    {
                        label: 'Actual',
                        data: actualData,
                        backgroundColor: '#2563eb',
                        borderRadius: 8,
                        borderSkipped: false,
                        barThickness: 24
                    },
                    {
                        label: 'Target',
                        data: targetData,
                        backgroundColor: '#cbd5e1',
                        borderRadius: 8,
                        borderSkipped: false,
                        barThickness: 24
                    }
                ]
            },

            options: {

                responsive: true,
                maintainAspectRatio: false,

                plugins: {

                    legend: {
                        position: 'top',
                        align: 'end'
                    },

                    tooltip: {
                        callbacks: {
                            label: function (context) {
                                return context.dataset.label +
                                    " : " +
                                    formatNumber(context.raw) + " kWh";
                            }
                        }
                    }
                },

                scales: {

                    x: {
                        grid: {
                            display: false
                        },
                        ticks: {
                            color: '#012778'
                        }
                    },

                    y: {
                        beginAtZero: true,

                        ticks: {
                            color: '#012778',
                            callback: function (value) {
                                return formatNumber(value) + ' kWh';
                            }
                        }
                    }
                }
            }
        });
    }

    // ==========================================
    // INIT
    // ==========================================
    var init = function (FromDate, ToDate) {
        loadExecutiveDashboardTargetVsActual(FromDate, ToDate);
    };

    return {
        init: init
    };

})();