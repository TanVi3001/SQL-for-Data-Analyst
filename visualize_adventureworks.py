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
    if args.live:
        render_live(connection_string, args.year, args.out)


if __name__ == "__main__":
    main()
