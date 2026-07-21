var ExecutiveDashboardMonthlyConsumptionTrend = (function () {

    var monthlyTrendChart = null;
    var currentFromDate = '';
    var currentToDate = '';

    var loadExecutiveDashboardMonthlyConsumptionTrend = function (FromDate, ToDate, Mode) {

        $.ajax({
            type: "POST",
            url: "TBSEnergyMeterDashboard.asmx/ExecutiveDashboardMonthlyConsumptionTrend",
            data: JSON.stringify({ FromDate: FromDate, ToDate: ToDate, Mode: Mode }),
            contentType: "application/json; charset=utf-8",
            dataType: "json",

            success: function (response) {

                var data = response.d;

                if (typeof data === "string") {
                    data = JSON.parse(data);
                }

                bindMonthlyTrend(data, Mode);
            },

            error: function (xhr) {
                console.log(xhr.responseText);
            }
        });
    };

    // =========================
    // BIND CHART
    // =========================
    function bindMonthlyTrend(list, mode) {

        if (!list || list.length === 0) {
            if (monthlyTrendChart) {
                monthlyTrendChart.destroy();
                monthlyTrendChart = null;
            }
            return;
        }

        var labels = [];
        var grid = [];
        var previousGrid = [];

        $.each(list, function (i, item) {

            labels.push(item.MonthName || "NA");
            grid.push(Number(item.GridValue || 0));
            previousGrid.push(Number(item.PreviousGridValue || 0));
        });

        if (monthlyTrendChart) {
            monthlyTrendChart.destroy();
        }

        var ctx = document.getElementById("monthlyTrendChart");
        if (!ctx) return;

        monthlyTrendChart = new Chart(ctx, {
            type: 'line',
            data: {
                labels: labels,
                datasets: [
                    {
                        label: 'Daily Consumption',
                        data: grid,
                        backgroundColor: 'rgba(30, 68, 136, 0.2)',
                        borderColor: '#1e4488',
                        borderWidth: 2,
                        fill: true,
                        tension: 0.4,
                        pointRadius: 0
                    }
                ]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: { display: false }
                },
                scales: {
                    x: {
                        grid: { color: '#f0f0f0' },
                        ticks: { color: '#012778' }
                    },
                    y: {
                        beginAtZero: true,
                        grid: { color: '#f0f0f0' },
                        ticks: { color: '#012778' }
                    }
                }
            }
        });
    }

    var init = function (FromDate, ToDate, Mode) {
        currentFromDate = FromDate;
        currentToDate = ToDate;
        loadExecutiveDashboardMonthlyConsumptionTrend(FromDate, ToDate, Mode || '12M');
    };

    function refresh(FromDate, ToDate) {
        if (!FromDate || !ToDate || FromDate > ToDate) {
            return false;
        }

        init(FromDate, ToDate, 'dateRange');
        return false;
    }

    return {
        init: init,
        refresh: refresh
    };

})();