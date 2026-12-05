#!/usr/bin/env python3
"""Render the AdventureWorks portfolio charts from documented checks or SQL Server."""
import argparse
from datetime import date
from pathlib import Path
import textwrap

import matplotlib
matplotlib.use("Agg")
from matplotlib import pyplot as plt, ticker
import numpy as np

ROOT = Path(__file__).resolve().parent
ANSWER = "Đáp án 45 bài SQL"
NAVY = "#14253c"
BLUE = "#3565c0"
TEAL = "#087d75"
GOLD = "#a86a12"
GRAY = "#e4ebf5"

plt.rcParams.update({
    "font.family": "DejaVu Sans", "font.size": 11,
    "axes.spines.top": False, "axes.spines.right": False,
    "axes.labelcolor": NAVY, "axes.titlecolor": NAVY,
    "xtick.color": NAVY, "ytick.color": NAVY, "text.color": NAVY,
})


def vn(number, decimals=0):
    return f"{number:,.{decimals}f}".translate(str.maketrans({",": ".", ".": ","}))


def figure(title, source, panels=2, *, height=5.2):
    fig, axes = plt.subplots(1, panels, figsize=(12.8, height), squeeze=False, layout="constrained")
    fig.set_facecolor("#f5f8fd")
    fig.suptitle(f"{title}\n{source}", fontsize=16, weight="bold", x=0.035, ha="left")
    for ax in axes[0]:
        ax.set_facecolor("#f5f8fd")
        ax.set_axisbelow(True)
        ax.spines[["left", "bottom"]].set_color("#bdcada")
        ax.tick_params(length=0, pad=6)
    return fig, axes[0]


def bar_labels(ax, rows, title, *, xlabel="", divisor=1, digits=0, color=BLUE):
    names, raw = zip(*rows)
    values = [float(value) / divisor for value in raw]
    bars = ax.barh(list(names), values, color=color, height=0.58)
    ax.invert_yaxis()
    ax.set_title(title, loc="left", pad=12)
    ax.set_xlabel(xlabel)
    ax.set_xlim(0, max(max(values), 1) * 1.23)
    ax.xaxis.set_major_formatter(ticker.FuncFormatter(lambda value, _: vn(value)))
    ax.grid(axis="x", color=GRAY)
    ax.bar_label(bars, labels=[vn(v, digits) for v in values], padding=6)


def save(fig, output, name):
    target = output / f"{name}.png"
    fig.savefig(target, dpi=145)
    plt.close(fig)
    print(target)


def render_documented(output):
    # These are exact checkpoints printed in the answer key, with no inferred monthly series.
    categories = [("Bikes", 36_313_572.48), ("Components", 5_612_935.34),
                  ("Clothing", 1_068_708.93), ("Accessories", 676_672.75)]
    total_revenue = 43_671_889.50
    assert round(sum(value for _, value in categories), 2) == total_revenue

    fig, (ax, bx) = figure("01  |  Phạm vi dữ liệu AdventureWorks2025",
                           f"{ANSWER} · Bài 11, 12, 17 và 33")
    bar_labels(ax, [("Toàn kỳ", 31_465), ("Năm 2024", 14_244)],
               "Đơn đã giao (Status = 5)", xlabel="Đơn")
    bar_labels(bx, [("Hồ sơ khách hàng", 19_820), ("Đã từng đặt đơn", 19_119),
                    ("Mua trong năm 2024", 11_145)],
               "Khách hàng theo phạm vi", xlabel="Khách", color=TEAL)
    save(fig, output, "01-data-coverage")

    fig, (ax, bx) = figure("02  |  Khách hàng mới, quay lại và phân khúc RFM",
                           f"{ANSWER} · Bài 40 và 41")
    wedges, _, _ = ax.pie([295, 105], startangle=90, counterclock=False,
                          colors=[TEAL, BLUE], wedgeprops={"width": .35, "edgecolor": "white"},
                          autopct=lambda pct: f"{vn(pct, 2)}%", pctdistance=.83,
                          textprops={"color": "white", "weight": "bold"})
    ax.text(0, 0, "400\nkhách", ha="center", va="center", fontsize=17, weight="bold")
    ax.legend(wedges, ["Khách mới · 295", "Quay lại · 105"],
              loc="lower center", bbox_to_anchor=(.5, -.07), frameon=False)
    ax.set_title("Cơ cấu khách mua tháng 01/2024", loc="left")
    bar_labels(bx, [("Thông thường", 9_880), ("Cần chăm sóc", 8_762), ("VIP", 477)],
               "Phân khúc trên 19.119 khách", xlabel="Khách", color=TEAL)
    save(fig, output, "02-customer-and-rfm")

    fig, (ax, bx) = figure("03  |  Cơ cấu doanh thu tiền hàng năm 2024",
                           f"{ANSWER} · Bài 12 và 23 · Đối chiếu theo danh mục chính")
    bar_labels(ax, categories, "Doanh thu theo danh mục", xlabel="Triệu đơn vị tiền",
               divisor=1_000_000, digits=2)
    cumulative = np.cumsum([value for _, value in categories]) / total_revenue * 100
    bx.plot([name for name, _ in categories], cumulative, marker="o", color=TEAL, lw=2.4)
    bx.axhline(70, color=GOLD, linestyle="--", lw=1.5, label="Ngưỡng tham chiếu 70%")
    bx.annotate(f"{vn(cumulative[0], 2)}%", (0, cumulative[0]), xytext=(6, 9),
                textcoords="offset points", weight="bold")
    bx.set_ylim(60, 108)
    bx.yaxis.set_major_formatter(ticker.PercentFormatter())
    bx.grid(axis="y", color=GRAY)
    bx.legend(loc="lower right", frameon=False)
    bx.set_title("Tỷ trọng lũy kế theo danh mục chính", loc="left")
    save(fig, output, "03-sales-category-mix")

    fig, (ax, bx) = figure("04  |  Kiểm tra danh mục sản phẩm bằng SQL",
                           f"{ANSWER} · Bài 08, 19 và 22 · Các tiêu chí có thể giao nhau")
    bars = ax.bar(["Có giá bán", "Chưa có giá bán"], [304, 200], color=[TEAL, "#8397ba"], width=.58)
    ax.bar_label(bars, padding=5)
    ax.set_ylim(0, 365)
    ax.grid(axis="y", color=GRAY)
    ax.set_ylabel("Sản phẩm")
    ax.set_title("Phân nhóm giá trên 504 mã sản phẩm", loc="left")
    bar_labels(bx, [("Chưa từng bán", 238), ("Thiếu danh mục con", 209)],
               "Chỉ tiêu kiểm tra độc lập", xlabel="Sản phẩm", color=BLUE)
    save(fig, output, "04-catalog-checks")


def count_bars(ax, rows, title):
    labels, values = zip(*rows)
    bars = ax.bar(labels, values, color=[TEAL, BLUE, "#8397ba"][:len(rows)], width=0.55)
    ax.bar_label(bars, labels=[vn(v) for v in values], padding=6)
    ax.set_ylim(0, max(values) * 1.19)
    ax.yaxis.set_major_formatter(ticker.FuncFormatter(lambda value, _: vn(value)))
    ax.grid(axis="y", color=GRAY)
    ax.set_title(title, loc="left", pad=12)


def render_exercises(output):
    """Visualize checkpoints from all seven groups of the 45-exercise answer key."""
    fig, (ax, bx) = figure("Nhóm A  |  SELECT, lọc và đồng giá",
                           f"{ANSWER} · Bài 02, 03, 05, 07 và 08")
    bar_labels(ax, [("Tổng sản phẩm", 504), ("Thiếu màu", 248),
                    ("Chưa có giá bán", 200), ("Qua bộ lọc bài 03", 61)],
               "Số dòng theo từng điều kiện", xlabel="Sản phẩm")
    product_ids = [str(i) for i in range(749, 754)]
    prices = [3578.27] * len(product_ids)
    bx.scatter(product_ids, prices, color=TEAL, s=80, zorder=3)
    bx.set_ylim(0, 4300)
    bx.annotate("Cùng giá 3.578,27", (2, prices[2]), xytext=(0, 13),
                textcoords="offset points", ha="center", weight="bold")
    bx.set(xlabel="ProductID", ylabel="Giá niêm yết")
    bx.yaxis.set_major_formatter(ticker.FuncFormatter(lambda value, _: vn(value)))
    bx.grid(axis="y", color=GRAY)
    bx.set_title("TOP 5 theo giá · năm mã đồng giá", loc="left")
    save(fig, output, "exercises-a-select-filter")

    fig, (ax, bx) = figure("Nhóm B  |  COUNT, GROUP BY và HAVING",
                           f"{ANSWER} · Bài 10, 12 và 14")
    fields = ["Color", "ProductSubcategoryID"]
    populated = np.array([256, 295])
    ax.barh(fields, populated, color=TEAL, height=0.47, label="Có giá trị")
    ax.barh(fields, 504 - populated, left=populated, color="#b7c6df", height=0.47, label="NULL")
    for i, count in enumerate(populated):
        ax.text(count / 2, i, str(count), va="center", ha="center", color="white", weight="bold")
        ax.text((504 + count) / 2, i, str(504 - count), va="center", ha="center")
    ax.invert_yaxis()
    ax.set_xlim(0, 504)
    ax.set_xlabel("Sản phẩm")
    ax.set_title("COUNT(cột) chỉ đếm giá trị khác NULL", loc="left")
    ax.legend(frameon=False, loc="center", ncol=2)
    count_bars(bx, [("Khách mua\n2024", 11_145), ("Khách đạt\nngưỡng 100.000", 139)],
               "HAVING lọc còn 139 khách sau khi cộng doanh thu")
    bx.set_ylabel("Khách")
    save(fig, output, "exercises-b-aggregate-having")

    fig, (ax, bx) = figure("Nhóm C  |  JOIN và cấp dữ liệu",
                           f"{ANSWER} · Bài 16, 17, 18, 20, 21 và 28")
    stages = [("Đơn đã giao", 14_244), ("Dòng chi tiết", 56_721), ("Đơn vị hàng bán", 131_936)]
    count_bars(ax, stages,
               "Ba cấp đo trong báo cáo bán hàng 2024")
    bar_labels(bx, [("Mua trong 2024", 11_145), ("Từng mua ngoài 2024", 7_974), ("Chưa từng mua", 701)],
               "Ba nhóm loại trừ nhau trên 19.820 khách", xlabel="Khách", color=TEAL)
    save(fig, output, "exercises-c-join-grain")

    fig, (ax, bx) = figure("Nhóm D  |  Subquery, EXISTS và UNION ALL",
                           f"{ANSWER} · Bài 25, 26, 27 và 31")
    bar_labels(ax, [("Trên giá TB toàn bộ giá dương", 112), ("Trên giá TB cùng danh mục con", 116)],
               "Hai phép so giá với tập tham chiếu khác nhau", xlabel="Sản phẩm")
    periods = ["2023", "2024"]
    buyers = [3155, 11145]
    bx.hlines(periods, 0, buyers, color="#b7c6df", lw=3)
    bx.scatter(buyers, periods, color=TEAL, s=88, zorder=3)
    for period, buyer_count in zip(periods, buyers):
        bx.annotate(vn(buyer_count), (buyer_count, period), xytext=(8, 0),
                    textcoords="offset points", va="center", weight="bold")
    bx.scatter([5796], ["2024"], color=GOLD, s=70, zorder=3)
    bx.annotate("5.796 mua Bikes", (5796, "2024"), xytext=(0, 14),
                textcoords="offset points", ha="center", color=GOLD)
    bx.invert_yaxis()
    bx.set_xlim(0, 14_000)
    bx.set_xlabel("Khách mua trong từng năm")
    bx.xaxis.set_major_formatter(ticker.FuncFormatter(lambda value, _: vn(value)))
    bx.grid(axis="x", color=GRAY)
    bx.set_title("UNION ALL ghép thành 14.300 dòng", loc="left")
    save(fig, output, "exercises-d-subqueries-and-sets")

    fig, (ax, bx) = figure("Nhóm E  |  Window functions và bố cục Pivot",
                           f"{ANSWER} · Bài 35–38 · Minh họa cấu trúc kết quả năm 2024")
    months = np.arange(1, 13)
    ax.scatter(months[0], 0, s=128, facecolors="none", edgecolors=GOLD, linewidths=2, label="Chưa có kỳ trước")
    ax.scatter(months[1:], [0] * 11, s=78, color=TEAL, label="Có kỳ trước để so sánh")
    ax.set_xticks(months, [f"{m:02d}" for m in months])
    ax.set_xlim(.4, 12.6)
    ax.set_ylim(-.5, .55)
    ax.set_yticks([])
    ax.set_xlabel("Tháng trong năm 2024")
    ax.legend(loc="lower left", frameon=False)
    ax.spines["left"].set_visible(False)
    ax.set_title("LAG · tháng 01 có PreviousRevenue = NULL", loc="left")
    bx.imshow(np.zeros((10, 12)), vmin=0, vmax=1, cmap=matplotlib.colors.ListedColormap(["#c7d9f2"]), aspect="auto")
    bx.set_xticks(np.arange(12), [f"{m:02d}" for m in months])
    bx.set_yticks([0, 4, 9], ["1", "5", "10"])
    bx.set_xticks(np.arange(-.5, 12, 1), minor=True)
    bx.set_yticks(np.arange(-.5, 10, 1), minor=True)
    bx.tick_params(which="minor", length=0)
    bx.grid(which="minor", color="white", linewidth=1.2)
    bx.text(5.5, 4.5, "120 ô báo cáo\nVùng × tháng", va="center", ha="center",
            fontsize=14, weight="bold", bbox={"facecolor": "white", "edgecolor": "none", "pad": 8})
    bx.set(xlabel="Tháng", ylabel="Vùng (thứ tự dòng)")
    bx.set_title("Pivot · lưới 10 vùng × 12 tháng", loc="left")
    save(fig, output, "exercises-e-window-and-pivot")

    fig, (ax, bx) = figure("Nhóm F  |  Cohort và đối soát tiền hàng",
                           f"{ANSWER} · Bài 42 và 43")
    count_bars(ax, [("01/2024", 295), ("02/2024", 265)], "Quy mô hai cohort đầu năm")
    ax.set_ylabel("Khách tại tháng mua đầu tiên")
    max_diff, threshold = 0.000050, 0.01
    bx.hlines(0, max_diff, threshold, lw=3, color="#b7c6df")
    bx.scatter([max_diff, threshold], [0, 0], s=115, color=[TEAL, GOLD], zorder=3)
    bx.set_xscale("log")
    bx.set_xlim(0.000022, 0.04)
    bx.set_xticks([0.0001, 0.001, 0.01], ["0,0001", "0,001", "0,01"])
    bx.set_ylim(-1, 1)
    bx.set_yticks([])
    bx.spines["left"].set_visible(False)
    bx.grid(axis="x", color=GRAY)
    bx.annotate("Lệch tối đa\n0,000050", (max_diff, 0), xytext=(6, 20), textcoords="offset points")
    bx.annotate("Ngưỡng\n0,01", (threshold, 0), xytext=(-6, 20), textcoords="offset points", ha="right")
    bx.set_xlabel("Chênh lệch tiền tuyệt đối · thang log")
    bx.set_title("0 trên 31.465 đơn vượt ngưỡng", loc="left")
    save(fig, output, "exercises-f-cohort-and-reconciliation")

    fig, (ax, bx) = figure("Nhóm G  |  DDL, DML và ROLLBACK",
                           f"{ANSWER} · Bài 44–45 · Bảng tạm 20 sản phẩm thực hành")
    phases = ["Trước", "Sau UPDATE", "Sau DELETE", "Sau ROLLBACK"]
    row_counts = [20, 20, 15, 20]
    ax.step(phases, row_counts, where="post", lw=2.8, color=BLUE)
    ax.scatter(phases, row_counts, color=TEAL, s=66, zorder=3)
    for i, count in enumerate(row_counts):
        ax.annotate(str(count), (i, count), xytext=(0, 8), textcoords="offset points", ha="center")
    ax.set_ylim(12, 23)
    ax.set_ylabel("Dòng trong bảng tạm")
    ax.grid(axis="y", color=GRAY)
    ax.set_title("Số dòng qua từng bước của transaction", loc="left")
    bar_labels(bx, [("UPDATE", 5), ("DELETE", 5), ("EXCEPT trước → sau", 0), ("EXCEPT sau → trước", 0)],
               "Dòng bị tác động và kiểm tra sau rollback", xlabel="Dòng", color=TEAL)
    save(fig, output, "exercises-g-transaction")




def query(connection, sql, *parameters):
    cursor = connection.cursor()
    try:
        return cursor.execute(sql, *parameters).fetchall()
    finally:
        cursor.close()


SHIPPED_IN_YEAR = "h.Status = 5 AND h.OrderDate >= ? AND h.OrderDate < ?"
MONTHLY = f"""
SELECT MONTH(h.OrderDate), SUM(h.SubTotal), COUNT(*)
FROM Sales.SalesOrderHeader AS h
WHERE {SHIPPED_IN_YEAR}
GROUP BY MONTH(h.OrderDate) ORDER BY MONTH(h.OrderDate);
"""
TERRITORIES = f"""
SELECT COALESCE(t.Name, N'Không có vùng'), SUM(h.SubTotal)
FROM Sales.SalesOrderHeader AS h
LEFT JOIN Sales.SalesTerritory AS t ON t.TerritoryID = h.TerritoryID
WHERE {SHIPPED_IN_YEAR}
GROUP BY t.TerritoryID, t.Name ORDER BY SUM(h.SubTotal) DESC, t.TerritoryID;
"""
PRODUCTS = f"""
SELECT TOP (5) p.Name, SUM(d.LineTotal)
FROM Sales.SalesOrderHeader AS h
JOIN Sales.SalesOrderDetail AS d ON d.SalesOrderID = h.SalesOrderID
JOIN Production.Product AS p ON p.ProductID = d.ProductID
WHERE {SHIPPED_IN_YEAR}
GROUP BY p.ProductID, p.Name ORDER BY SUM(d.LineTotal) DESC, p.ProductID;
"""
SUBCATEGORIES = f"""
SELECT COALESCE(s.Name, N'Không có danh mục con'), SUM(d.LineTotal)
FROM Sales.SalesOrderHeader AS h
JOIN Sales.SalesOrderDetail AS d ON d.SalesOrderID = h.SalesOrderID
JOIN Production.Product AS p ON p.ProductID = d.ProductID
LEFT JOIN Production.ProductSubcategory AS s ON s.ProductSubcategoryID = p.ProductSubcategoryID
WHERE {SHIPPED_IN_YEAR}
GROUP BY s.ProductSubcategoryID, s.Name
ORDER BY SUM(d.LineTotal) DESC, s.ProductSubcategoryID;
"""
COHORT = """
;WITH ShippedActivity AS (
    SELECT DISTINCT CustomerID, DATEFROMPARTS(YEAR(OrderDate), MONTH(OrderDate), 1) AS ActivityMonth
    FROM Sales.SalesOrderHeader WHERE Status = 5 AND OrderDate < ?
), FirstMonth AS (
    SELECT CustomerID, MIN(ActivityMonth) AS CohortMonth
    FROM ShippedActivity GROUP BY CustomerID
)
SELECT MONTH(f.CohortMonth), DATEDIFF(month, f.CohortMonth, a.ActivityMonth), COUNT(*)
FROM FirstMonth AS f JOIN ShippedActivity AS a ON a.CustomerID = f.CustomerID
WHERE f.CohortMonth >= ?
GROUP BY f.CohortMonth, a.ActivityMonth ORDER BY f.CohortMonth, a.ActivityMonth;
"""
DEPARTMENTS = """
SELECT d.Name, COUNT(DISTINCT e.BusinessEntityID)
FROM HumanResources.Department AS d
LEFT JOIN HumanResources.EmployeeDepartmentHistory AS h
    ON h.DepartmentID = d.DepartmentID AND h.EndDate IS NULL
LEFT JOIN HumanResources.Employee AS e ON e.BusinessEntityID = h.BusinessEntityID AND e.CurrentFlag = 1
GROUP BY d.DepartmentID, d.Name ORDER BY COUNT(DISTINCT e.BusinessEntityID) DESC, d.DepartmentID;
"""
JOB_TITLES = """
SELECT TOP (6) JobTitle, COUNT(*)
FROM HumanResources.Employee WHERE CurrentFlag = 1
GROUP BY JobTitle ORDER BY COUNT(*) DESC, JobTitle;
"""


def render_sales(output, year, monthly, territories):
    fig, (ax, bx) = figure(f"SQL Server  |  Xu hướng và vùng bán hàng · {year}",
                           "Đơn đã giao (Status = 5) · Doanh thu dùng SalesOrderHeader.SubTotal")
    months, revenue, _ = zip(*monthly)
    ax.plot(months, [float(v) / 1e6 for v in revenue], marker="o", color=TEAL, lw=2.4)
    ax.set_xticks(range(1, 13))
    ax.set_xlim(.7, 12.3)
    ax.set_xlabel("Tháng")
    ax.set_ylabel("Triệu đơn vị tiền")
    ax.set_title("Doanh thu theo tháng có đơn", loc="left")
    ax.grid(axis="y", color=GRAY)
    bar_labels(bx, [(row[0], row[1]) for row in territories], "Doanh thu theo vùng",
               xlabel="Triệu đơn vị tiền", divisor=1e6, digits=2)
    save(fig, output, "live-01-monthly-and-territories")


def render_products(output, year, products, subcategories):
    fig, (ax, bx) = figure(f"SQL Server  |  Sản phẩm và Pareto danh mục con · {year}",
                           "SalesOrderDetail.LineTotal · Gồm cả nhóm thiếu danh mục con nếu có")
    bar_labels(ax, [(textwrap.fill(row[0], 22), row[1]) for row in products], "Top 5 sản phẩm",
               xlabel="Triệu đơn vị tiền", divisor=1e6, digits=2)
    values = np.asarray([float(row[1]) for row in subcategories])
    cumulative = np.cumsum(values) / values.sum() * 100
    x = np.arange(1, len(values) + 1)
    bx.plot(x, cumulative, marker=".", color=TEAL)
    bx.axhline(70, color=GOLD, linestyle="--", label="70%")
    first_crossing = int(np.searchsorted(cumulative, 70))
    bx.scatter(x[first_crossing], cumulative[first_crossing], color=GOLD, zorder=3)
    bx.set(xlabel="Số danh mục con theo doanh thu giảm dần", ylabel="Tỷ trọng lũy kế",
           ylim=(0, 106))
    bx.yaxis.set_major_formatter(ticker.PercentFormatter())
    bx.set_title(f"Pareto · {first_crossing + 1} nhóm đạt ngưỡng 70%", loc="left")
    bx.grid(axis="y", color=GRAY)
    bx.legend(frameon=False)
    save(fig, output, "live-02-products-and-pareto")


def render_cohort(output, year, cohort, observed_through):
    cohort_sizes = {month: count for month, age, count in cohort if age == 0}
    counts = {(month, age): count for month, age, count in cohort}
    grid = np.full((12, 12), np.nan)
    for month, size in cohort_sizes.items():
        for age in range(observed_through - month + 1):
            grid[month - 1, age] = 100 * counts.get((month, age), 0) / size

    fig, (ax,) = figure(f"SQL Server  |  Giữ chân khách theo cohort · {year}",
                        "Cohort theo tháng mua đầu tiên · Ô trống là chưa quan sát hoặc cohort rỗng",
                        panels=1, height=6.9)
    image = ax.imshow(grid, cmap="Blues", vmin=0, vmax=100, aspect="auto")
    fig.colorbar(image, ax=ax, format=ticker.PercentFormatter(), label="Tỷ lệ quay lại")
    ax.set_xticks(range(12))
    ax.set_yticks(range(12), [f"{m:02d}/{year} · n={vn(cohort_sizes.get(m, 0))}" for m in range(1, 13)])
    ax.set_xlabel("Số tháng kể từ lần mua đầu tiên")
    for (row, col), value in np.ndenumerate(grid):
        if np.isfinite(value):
            ax.text(col, row, vn(value, 1), ha="center", va="center", fontsize=9,
                    color="white" if value > 55 else NAVY)
    save(fig, output, "live-03-cohort-heatmap")


def render_hr(output, departments, jobs):
    fig, (ax, bx) = figure("SQL Server  |  Nhân sự hiện tại",
                           "CurrentFlag = 1 · Phòng ban chỉ dùng bản ghi lịch sử đang mở", height=7)
    labels, headcounts = zip(*departments)
    positions = np.arange(len(labels))
    ax.hlines(positions, 0, headcounts, color="#a6c4da")
    ax.scatter(headcounts, positions, color=TEAL)
    ax.set_yticks(positions, labels)
    ax.invert_yaxis()
    ax.set_xlabel("Nhân viên")
    ax.set_title("Quy mô theo phòng ban", loc="left")
    ax.grid(axis="x", color=GRAY)
    bar_labels(bx, [(textwrap.fill(row[0], 22), row[1]) for row in jobs], "6 chức danh đông nhất",
               xlabel="Nhân viên", color=TEAL)
    save(fig, output, "live-04-hr-headcount")


def render_live(connection_string, year, output):
    try:
        import pyodbc
    except ImportError as error:
        raise SystemExit("Install pyodbc to use --live.") from error
    start, end = date(year, 1, 1), date(year + 1, 1, 1)
    connection = pyodbc.connect(connection_string, timeout=8, autocommit=True)
    try:
        monthly = query(connection, MONTHLY, start, end)
        if not monthly:
            raise SystemExit(f"No shipped orders found for {year}. Choose a year present in the data.")
        territories = query(connection, TERRITORIES, start, end)
        products = query(connection, PRODUCTS, start, end)
        subcategories = query(connection, SUBCATEGORIES, start, end)
        cohort = query(connection, COHORT, end, start)
        departments = query(connection, DEPARTMENTS)
        jobs = query(connection, JOB_TITLES)
        last_date = query(connection, """
            SELECT MAX(CAST(OrderDate AS date))
            FROM Sales.SalesOrderHeader WHERE Status = 5;
        """)[0][0]
    finally:
        connection.close()
    # Keep the final month blank if this backup ends mid-month.
    import calendar
    last_full_month = 12
    if last_date.year == year:
        last_full_month = last_date.month - (last_date.day < calendar.monthrange(year, last_date.month)[1])
    render_sales(output, year, monthly, territories)
    render_products(output, year, products, subcategories)
    render_cohort(output, year, cohort, last_full_month)
    render_hr(output, departments, jobs)


def main():
    import os
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, default=ROOT / "assets" / "charts")
    parser.add_argument("--live", action="store_true", help="Also run read-only SQL Server queries.")
    parser.add_argument("--year", type=int, choices=range(1900, 9999), metavar="YYYY", default=2024)
    args = parser.parse_args()
    connection_string = os.environ.get("ADVENTUREWORKS_ODBC")
    if args.live and not connection_string:
        parser.error("--live requires ADVENTUREWORKS_ODBC.")
    args.out.mkdir(parents=True, exist_ok=True)
    render_documented(args.out)
    render_exercises(args.out)
    if args.live:
        render_live(connection_string, args.year, args.out)


if __name__ == "__main__":
    main()
