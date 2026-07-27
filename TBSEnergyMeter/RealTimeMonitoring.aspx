<%@ Page Title="Real-Time Monitoring" Language="C#" MasterPageFile="~/Site.master"
    AutoEventWireup="true" CodeFile="RealTimeMonitoring.aspx.cs" Inherits="RealTimeMonitoring" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
    <link href="assets/js/all.min.css" rel="stylesheet" type="text/css" />
    <style>
    :root {
        --bg:#f4f6fb; --surface:#ffffff;
        --navy:#0d2147; --navy-mid:#1a3461;
        --accent-blue:#1e5fd4;
        --on-green:#16a34a; --off-red:#dc2626; --warn-orange:#f59e0b;
        --text-primary:#012778fa; --text-secondary:#012778fa; --text-muted:#012778fa;
        --border:#dde3ef;
        --shadow-sm:0 1px 4px rgba(13,33,71,.07);
        --shadow-md:0 4px 16px rgba(13,33,71,.09);
        --shadow-lg:0 10px 30px rgba(13,33,71,.14);
    }
    *{box-sizing:border-box;margin:0;padding:0;}
    body{font-family:'DM Sans',sans-serif;background:var(--bg);color:var(--text-primary);min-height:100vh;}
    /* SUMMARY BAR */
    .sumbar{background:var(--navy-mid);padding:7px 28px;display:flex;gap:24px;
        align-items:center;flex-wrap:wrap;border-bottom:1px solid rgba(255,255,255,.07);}
    .si{display:flex;align-items:center;gap:7px;}
    .si-label{font-size:10.5px;color:#7a9cc9;font-weight:500;text-transform:uppercase;letter-spacing:.05em;}
    .si-val{font-size:12.5px;font-weight:700;color:#e2eaf6;font-family:'DM Mono',monospace;}
    .si-div{width:1px;height:20px;background:rgba(255,255,255,.1);}

    /* MAIN — Modified to display two panels side-by-side */
    .main{padding:20px 24px;display:flex;flex-direction:row;gap:18px;
        max-width:100%;margin:0 auto;}

    /* PANEL — Modified to stretch and fit evenly inside the row container */
    .panel{flex:1;background:var(--surface);border-radius:16px;border:1px solid var(--border);
        box-shadow:var(--shadow-md);overflow:hidden;display:flex;flex-direction:column;}
    .panel-hdr{padding:12px 20px 10px;display:flex;align-items:center;gap:10px;
        border-bottom:1px solid #eef1f6;background:linear-gradient(to right,#fff,#f8fafd);}
    .ph-icon{width:30px;height:30px;border-radius:8px;display:flex;align-items:center;
        justify-content:center;font-size:14px;}
    .ph-icon.c{background:#e0f2fe;}
    .ph-icon.h{background:#fff7ed;}
    .ph-title{font-size:11px;font-weight:800;letter-spacing:.07em;text-transform:uppercase;}
    .ph-title.c{color:var(--accent-blue);}
    .ph-title.h{color:#ea580c;}
    .ph-pills{margin-left:auto;display:flex;gap:7px;}
    .pill{font-size:10px;font-weight:600;padding:2px 9px;border-radius:20px;}
    .pill-kw {background:#eff6ff;color:var(--accent-blue);}
    .pill-alt{background:#fee2e2;color:var(--off-red);}
    .pill-off{background:#fef3c7;color:#92400e;}

    /* DIAGRAM — horizontal scroll container */
    .diagram{padding:18px 20px 16px;position:relative;overflow-x:auto;flex:1;}
    .svg-layer{position:absolute;inset:0;width:100%;height:100%;
        pointer-events:none;overflow:visible;z-index:0;}

    /* HORIZONTAL HIERARCHY */
    .hier-h{
        display:flex;
        flex-direction:row;
        align-items:center;
        gap:0;
        position:relative;
        z-index:1;
        min-width:fit-content;
    }
    .col{
        display:flex;
        flex-direction:column;
        align-items:center;
        justify-content:center;
        gap:10px;
        padding:0 28px;
        flex-shrink:0;
    }
    .col:first-child{padding-left:4px;}
    .col:last-child {padding-right:4px;}

    /* COMPACT NODE CARD */
    .node{
        background:#fff;
        border:1.5px solid var(--border);
        border-radius:10px;
        padding:8px 8px 7px;
        display:flex;flex-direction:column;align-items:center;text-align:center;
        gap:3px;
        width:88px;
        transition:transform .15s,box-shadow .15s,border-color .15s;
        cursor:default;
        position:relative;
        box-shadow:var(--shadow-sm);
        flex-shrink:0;
    }
    .node:hover{transform:translateY(-2px) scale(1.03);box-shadow:var(--shadow-lg);z-index:5;}
    .node.on  {border-color:#86efac;}
    .node.off {border-color:#fca5a5;background:#fffafa;}
    .node.warn{border-color:var(--warn-orange);background:#fffdf5;}

    .n-icon{width:30px;height:30px;border-radius:50%;
        display:flex;align-items:center;justify-content:center;font-size:13px;}
    .on   .n-icon{background:#dcfce7;}
    .off  .n-icon{background:#fee2e2;}
    .warn .n-icon{background:#fff7ed;}

    .n-name{font-size:9.5px;font-weight:600;color:var(--text-secondary);line-height:1.2;}
    .n-val{font-family:'DM Mono',monospace;font-size:15px;font-weight:700;
        color:var(--text-primary);line-height:1;}
    .n-val sup{font-size:9px;font-weight:500;color:var(--text-muted);font-family:'DM Sans',sans-serif;}
    .n-status{display:flex;align-items:center;gap:4px;font-size:9.5px;font-weight:600;}
    .dot{width:6px;height:6px;border-radius:50%;}
    .dot.on {background:var(--on-green);}
    .dot.off{background:var(--off-red);}
    .n-status.on {color:var(--on-green);}
    .n-status.off{color:var(--off-red);}

    .alert-badge{
        position:absolute;top:-6px;right:-6px;
        width:17px;height:17px;border-radius:50%;
        background:var(--warn-orange);color:#fff;
        font-size:9px;font-weight:800;
        display:flex;align-items:center;justify-content:center;
        box-shadow:0 2px 6px rgba(245,158,11,.45);
        animation:apulse 2s ease-in-out infinite;
    }
    @keyframes apulse{
        0%,100%{box-shadow:0 2px 6px rgba(245,158,11,.4)}
        50%{box-shadow:0 2px 14px rgba(245,158,11,.75)}
    }

    /* FLOW LINES — horizontal animation (left→right) */
    .flow-active{
        stroke-dasharray:8 5;stroke-dashoffset:0;
        animation:flowH 1.3s linear infinite;
    }
    .flow-inactive{
        stroke-dasharray:5 6;stroke-dashoffset:0;
        animation:flowHr 2s linear infinite;
    }
    @keyframes flowH {to{stroke-dashoffset:-26;}}
    @keyframes flowHr{to{stroke-dashoffset:-22;}}

    footer{text-align:center;padding:10px;font-size:11px;color:var(--text-muted);
        border-top:1px solid var(--border);background:#fff;margin-top:4px;}

    /* RESPONSIVE MEDIA QUERY — Collapse side-by-side view on small screens */
    @media(max-width:1150px){
        .main{flex-direction:column;padding:10px;}
        .sumbar{gap:10px;padding:7px 12px;}
        header{padding:0 14px;}
    }
</style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="main">
        <div class="panel">
            <div class="panel-hdr">
                <div class="card-title">
                    Chilled Water System</div>
                <div class="ph-pills">
                </div>
            </div>
            <div class="diagram" id="cd">
                <svg class="svg-layer" id="cs"></svg>
                <div class="hier-h">
                    <div class="col">
                        <div class="node on" id="c_ct">
                            <div class="n-icon">
                                🌀</div>
                            <div class="n-name">
                                Cooling Tower</div>
                            <div class="n-val">
                                <span class="val">0</span><sup>kW</sup></div>
                            <div class="n-status on" id="c_ctDot">
                                <span class="dot on" id="sc_ctDot"></span><span class="status-text">Off</span>
                            </div>
                        </div>
                    </div>
                    <div class="col">
                        <div class="node on" id="c_cp">
                            <div class="n-icon">
                                🚰</div>
                            <div class="n-name">
                                Condenser Pump</div>
                            <div class="n-val">
                                <span class="val">0</span><sup>kW</sup></div>
                            <div class="n-status on" id="c_cpDot">
                                <span class="dot on" id="sc_cpDot"></span><span class="status-text">Off</span>
                            </div>
                        </div>
                    </div>
                    <div class="col">
                        <div class="node on" id="c_ch1">
                            <div class="n-icon">
                                ❄️</div>
                            <div class="n-name">
                                Chiller 1</div>
                            <div class="n-val">
                                <span class="val">0</span><sup>kW</sup></div>
                            <div class="n-status on" id="ch1Dot">
                                <span class="dot on" id="sch1Dot"></span><span class="status-text">Off</span>
                            </div>
                        </div>
                        <div class="node warn" id="c_ch2">
                            <%--  <div class="alert-badge">
                                !</div>--%>
                            <div class="n-icon">
                                ⚠️</div>
                            <div class="n-name">
                                Chiller 2</div>
                            <div class="n-val">
                                <span class="val">0</span><sup>kW</sup></div>
                            <div class="n-status off" id="ch2Dot">
                                <span class="dot off" id="sch2Dot"></span><span class="status-text">Off</span>
                            </div>
                        </div>
                        <div class="node on" id="c_ch3">
                            <div class="n-icon">
                                ❄️</div>
                            <div class="n-name">
                                Chiller 3</div>
                            <div class="n-val">
                                <span class="val">0</span><sup>kW</sup></div>
                            <div class="n-status on" id="ch3Dot">
                                <span class="dot on" id="Sch3Dot"></span><span class="status-text">Off</span>
                            </div>
                        </div>
                    </div>
                    <div class="col">
                        <div class="node on" id="c_sp">
                            <div class="n-icon">
                                🔄</div>
                            <div class="n-name">
                                Sec Pump</div>
                            <div class="n-val">
                                <span class="val">0</span><su8p>kW</sup></div>
                            <div class="n-status on" id="spDot">
                                <span class="dot on" id="sspDot"></span><span class="status-text">Off</span></div>
                        </div>
                        <div class="node on" id="c_pp">
                            <div class="n-icon">
                                🔄</div>
                            <div class="n-name">
                                Pri Pump</div>
                            <div class="n-val">
                                <span class="val">0</span><sup>kW</sup></div>
                            <div class="n-status on" id="ppDot">
                                <span class="dot on" id="sppDot"></span><span class="status-text">Off</span></div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
        <div class="panel">
            <div class="panel-hdr">
                <div class="card-title">
                    Hot Water System</div>
                <div class="ph-pills">
                </div>
            </div>
            <div class="diagram" id="hd">
                <svg class="svg-layer" id="hs"></svg>
                <div class="hier-h">
                    <!-- Chilled Water -->
                    <div class="col">
                        <div class="node on" id="h_cw">
                            <div class="n-icon">
                                💧</div>
                            <div class="n-name">
                                Chilled Water</div>
                            <div class="n-val" id="lblChilledWater">
                                <span class="val">0</span><sup>kW</sup>
                            </div>
                            <div class="n-status on" id="stsChilledWater">
                                <span class="dot on"></span>
                            </div>
                        </div>
                    </div>
                    <!-- Heat Pumps -->
                    <div class="col">
                        <div class="node off" id="h_hp1">
                            <div class="n-icon">
                                🔥</div>
                            <div class="n-name">
                                Heat Pump 1</div>
                            <div class="n-val" id="lblHeatPump1">
                                <span class="val">0</span><sup>kW</sup>
                            </div>
                            <div class="n-status off" id="stsHeatPump1">
                                <span class="dot off"></span>
                            </div>
                        </div>
                        <div class="node off" id="h_hp2">
                            <div class="n-icon">
                                🔥</div>
                            <div class="n-name">
                                Heat Pump 2</div>
                            <div class="n-val" id="lblHeatPump2">
                                <span class="val">0</span><sup>kW</sup>
                            </div>
                            <div class="n-status off" id="stsHeatPump2">
                                <span class="dot off"></span>
                            </div>
                        </div>
                    </div>
                    <!-- Pumps -->
                    <div class="col">
                        <div class="node on" id="h_sp1">
                            <div class="n-icon">
                                🔄</div>
                            <div class="n-name">
                                Sec Pump 1</div>
                            <div class="n-val" id="lblSecPump1">
                                <span class="val">0</span><sup>kW</sup>
                            </div>
                            <div class="n-status on">
                                <span class="dot on"></span>
                            </div>
                        </div>
                        <div class="node on" id="h_sp2">
                            <div class="n-icon">
                                🔄</div>
                            <div class="n-name">
                                Sec Pump 2</div>
                            <div class="n-val" id="lblSecPump2">
                               <span class="val">0</span> <sup>kW</sup>
                            </div>
                            <div class="n-status on">
                                <span class="dot on"></span>
                            </div>
                        </div>
                        <div class="node off" id="h_hwp">
                            <div class="n-icon">
                                🌡️</div>
                            <div class="n-name">
                                Heat Water Pump</div>
                            <div class="n-val" id="lblHeatWaterPump">
                               <span class="val">0</span> <sup>kW</sup>
                            </div>
                            <div class="n-status off">
                                <span class="dot off"></span>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</asp:Content>
<asp:Content ID="Content3" ContentPlaceHolderID="MainContaintEndassett" runat="Server">
    <script>
// Clock (Added safe check to ensure script execution doesn't halt if #clock element is absent)
function tick(){
  const clockElement = document.getElementById('clock');
  if (clockElement) {
    clockElement.textContent = new Date().toLocaleTimeString('en-GB',{hour12:false});
  }
}
tick(); setInterval(tick,1000);

// Position helper — relative to scroll-parent diagram
function rel(el, container){
  const er = el.getBoundingClientRect();
  const cr = container.getBoundingClientRect();
  const scrollLeft = container.scrollLeft || 0;
  const scrollTop  = container.scrollTop  || 0;
  return {
    x:      er.left - cr.left + scrollLeft + er.width  / 2,
    y:      er.top  - cr.top  + scrollTop  + er.height / 2,
    top:    er.top  - cr.top  + scrollTop,
    bottom: er.top  - cr.top  + scrollTop  + er.height,
    left:   er.left - cr.left + scrollLeft,
    right:  er.left - cr.left + scrollLeft + er.width,
  };
}

// Reads the real ON/OFF state directly from the DOM node's class list.
// This is what makes the flow lines dynamic instead of hardcoded true/false.
function isNodeOn(nodeId){
  const el = document.getElementById(nodeId);
  return !!(el && el.classList.contains('on'));
}

// A connector is "active" only if BOTH endpoints are actually ON right now.
function isLinkActive(nodeIdA, nodeIdB){
  return isNodeOn(nodeIdA) && isNodeOn(nodeIdB);
}

// Horizontal straight line
function hline(svg, x1, y1, x2, y2, active){
  const el = document.createElementNS('http://www.w3.org/2000/svg','line');
  el.setAttribute('x1',x1); el.setAttribute('y1',y1);
  el.setAttribute('x2',x2); el.setAttribute('y2',y2);
  el.setAttribute('stroke', active ? '#3b82f6' : '#f87171');
  el.setAttribute('stroke-width', active ? '2' : '1.6');
  el.setAttribute('class', active ? 'flow-active' : 'flow-inactive');
  svg.appendChild(el);
}

// Horizontal cubic bezier (left→right, control points horizontal)
function hcurve(svg, x1, y1, x2, y2, active, offset){
  const off = offset || 36;
  const el  = document.createElementNS('http://www.w3.org/2000/svg','path');
  el.setAttribute('d', `M ${x1} ${y1} C ${x1+off} ${y1}, ${x2-off} ${y2}, ${x2} ${y2}`);
  el.setAttribute('fill','none');
  el.setAttribute('stroke', active ? '#3b82f6' : '#f87171');
  el.setAttribute('stroke-width', active ? '2' : '1.6');
  el.setAttribute('class', active ? 'flow-active' : 'flow-inactive');
  svg.appendChild(el);
}

// Resize SVG canvas to match its diagram container
function sizeSvg(svgId, diagId){
  const diag = document.getElementById(diagId);
  const svg  = document.getElementById(svgId);
  const inner = diag.querySelector('.hier-h');
  const w = Math.max(diag.scrollWidth, inner ? inner.scrollWidth + 40 : diag.offsetWidth);
  const h = diag.offsetHeight;
  svg.setAttribute('width',  w);
  svg.setAttribute('height', h);
  svg.setAttribute('viewBox', `0 0 ${w} ${h}`);
}

function drawLines() {

    /* ===============================
       CHILLED WATER SYSTEM
    =============================== */

    if (
        document.getElementById('cd') &&
        document.getElementById('cs')
    ) {

        sizeSvg('cs', 'cd');

        const cd = document.getElementById('cd');
        const csv = document.getElementById('cs');

        csv.innerHTML = '';

        // NOTE: underscore ids to match the current markup (c_ct, c_cp, ...),
        // not the old hyphenated ids (c-ct, c-cp, ...).
        const ct  = rel(document.getElementById('c_ct'),  cd);
        const cp  = rel(document.getElementById('c_cp'),  cd);

        const ch1 = rel(document.getElementById('c_ch1'), cd);
        const ch2 = rel(document.getElementById('c_ch2'), cd);
        const ch3 = rel(document.getElementById('c_ch3'), cd);

        const sp  = rel(document.getElementById('c_sp'),  cd);
        const pp  = rel(document.getElementById('c_pp'),  cd);

        // Cooling Tower -> Condenser Pump
        hline(
            csv, ct.right, ct.y, cp.left, cp.y,
            isLinkActive('c_ct', 'c_cp')
        );

        // Condenser Pump -> Chiller 1 / 2 / 3
        hcurve(
            csv, cp.right, cp.y, ch1.left, ch1.y,
            isLinkActive('c_cp', 'c_ch1'), 30
        );
        hcurve(
            csv, cp.right, cp.y, ch2.left, ch2.y,
            isLinkActive('c_cp', 'c_ch2'), 20
        );
        hcurve(
            csv, cp.right, cp.y, ch3.left, ch3.y,
            isLinkActive('c_cp', 'c_ch3'), 30
        );

        // Chiller 1 -> Sec Pump / Pri Pump
        hcurve(
            csv, ch1.right, ch1.y, sp.left, sp.y,
            isLinkActive('c_ch1', 'c_sp'), 32
        );
        hcurve(
            csv, ch1.right, ch1.y, pp.left, pp.y,
            isLinkActive('c_ch1', 'c_pp'), 28
        );

        // Chiller 2 -> Sec Pump / Pri Pump
        hcurve(
            csv, ch2.right, ch2.y, sp.left, sp.y,
            isLinkActive('c_ch2', 'c_sp'), 28
        );
        hcurve(
            csv, ch2.right, ch2.y, pp.left, pp.y,
            isLinkActive('c_ch2', 'c_pp'), 28
        );

        // Chiller 3 -> Sec Pump / Pri Pump
        hcurve(
            csv, ch3.right, ch3.y, sp.left, sp.y,
            isLinkActive('c_ch3', 'c_sp'), 32
        );
        hcurve(
            csv, ch3.right, ch3.y, pp.left, pp.y,
            isLinkActive('c_ch3', 'c_pp'), 28
        );
    }

    /* ===============================
       HOT WATER SYSTEM
    =============================== */

    if (
        document.getElementById('hd') &&
        document.getElementById('hs')
    ) {

        sizeSvg('hs', 'hd');

        const hd = document.getElementById('hd');
        const hsv = document.getElementById('hs');

        hsv.innerHTML = '';

        const cw  = rel(document.getElementById('h_cw'),  hd);
        const hp1 = rel(document.getElementById('h_hp1'), hd);
        const hp2 = rel(document.getElementById('h_hp2'), hd);
        const sp1 = rel(document.getElementById('h_sp1'), hd);
        const sp2 = rel(document.getElementById('h_sp2'), hd);
        const hwp = rel(document.getElementById('h_hwp'), hd);

        // Chilled Water → Heat Pump 1
        hcurve(
            hsv, cw.right, cw.y, hp1.left, hp1.y,
            isLinkActive('h_cw', 'h_hp1'), 35
        );

        // Chilled Water → Heat Pump 2
        hcurve(
            hsv, cw.right, cw.y, hp2.left, hp2.y,
            isLinkActive('h_cw', 'h_hp2'), 35
        );

        // Heat Pump 1 → Sec Pump 1
        hcurve(
            hsv, hp1.right, hp1.y, sp1.left, sp1.y,
            isLinkActive('h_hp1', 'h_sp1'), 35
        );

        // Heat Pump 1 → Heat Water Pump
        hcurve(
            hsv, hp1.right, hp1.y, hwp.left, hwp.y,
            isLinkActive('h_hp1', 'h_hwp'), 35
        );

        // Heat Pump 2 → Sec Pump 2
        hcurve(
            hsv, hp2.right, hp2.y, sp2.left, sp2.y,
            isLinkActive('h_hp2', 'h_sp2'), 35
        );

        // Heat Pump 2 → Heat Water Pump
        hcurve(
            hsv, hp2.right, hp2.y, hwp.left, hwp.y,
            isLinkActive('h_hp2', 'h_hwp'), 35
        );
    }
}

// Expose globally so the AJAX success handlers (Chilled Water / Hot Water
// binding scripts) can call window.drawLines() right after they finish
// toggling .on/.off classes, so the SVG reflects live status immediately
// instead of waiting for the next load/resize event.
window.drawLines = drawLines;

// Added extra layout buffers to render cleanly after components paint onto screen
window.addEventListener('load',   () => setTimeout(drawLines, 250));
window.addEventListener('resize', () => setTimeout(drawLines, 100));
    </script>
    <script>
        function getTodayDate() {
            var today = new Date();
            var yyyy = today.getFullYear();
            var mm = String(today.getMonth() + 1).padStart(2, '0'); // months are 0-based
            var dd = String(today.getDate()).padStart(2, '0');
            return yyyy + '-' + mm + '-' + dd; alert(getTodayDate);
        }
    </script>
    <script src="assets/js/HotWaterSystemInformation_init.js" type="text/javascript"></script>
    <script type="text/javascript">
        $(document).ready(function () {
            var todayDate = getTodayDate();
            HotWaterSystemInformation.init(getTodayDate);

        });
    </script>
    <script src="assets/js/Chilledwatersysteminformation_init .js" type="text/javascript"></script>
    <script type="text/javascript">
        $(document).ready(function () {
            var todayDate = getTodayDate();
            ChilledWaterSystemInformation.init(getTodayDate);
        });
    </script>
</asp:Content>
