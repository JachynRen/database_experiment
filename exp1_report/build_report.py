from pathlib import Path
from docx import Document
from docx.enum.section import WD_SECTION
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_CELL_VERTICAL_ALIGNMENT
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Inches, Pt, RGBColor

ROOT = Path(__file__).resolve().parent
OUT = ROOT / "数据库课程实验报告_SQL实验.docx"

doc = Document()
sec = doc.sections[0]
sec.page_width = Inches(8.5)
sec.page_height = Inches(11)
sec.top_margin = Inches(0.75)
sec.bottom_margin = Inches(0.7)
sec.left_margin = Inches(0.85)
sec.right_margin = Inches(0.85)

styles = doc.styles
styles["Normal"].font.name = "Arial"
styles["Normal"]._element.rPr.rFonts.set(qn("w:eastAsia"), "Hiragino Sans GB")
styles["Normal"].font.size = Pt(10.5)
styles["Normal"].paragraph_format.space_after = Pt(6)
styles["Normal"].paragraph_format.line_spacing = 1.25
for name, size in [("Title", 22), ("Heading 1", 15), ("Heading 2", 12)]:
    s = styles[name]
    s.font.name = "Arial"
    s._element.rPr.rFonts.set(qn("w:eastAsia"), "Hiragino Sans GB")
    s.font.size = Pt(size)
    s.font.color.rgb = RGBColor(0, 0, 0)

title = doc.add_paragraph(style="Title")
title.alignment = WD_ALIGN_PARAGRAPH.CENTER
title.add_run("数据库课程实验报告 SQL 实验")
title_ppr = title._p.get_or_add_pPr()
title_border = title_ppr.find(qn("w:pBdr"))
if title_border is not None:
    title_ppr.remove(title_border)
p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
r = p.add_run("MySQL 8.0 银行数据库")
r.bold = True; r.font.size = Pt(13)
doc.add_paragraph("")

table = doc.add_table(rows=6, cols=2)
table.style = "Table Grid"
labels = ["姓名", "学号", "专业", "年级", "院系", "电子邮箱"]
for i, label in enumerate(labels):
    table.cell(i, 0).text = label
    table.cell(i, 1).text = "待填写"
    table.cell(i, 0).vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.CENTER
    table.cell(i, 1).vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.CENTER
    for run in table.cell(i, 0).paragraphs[0].runs:
        run.bold = True
    table.cell(i, 0).width = Inches(1.5)
    table.cell(i, 1).width = Inches(4.8)
doc.add_paragraph("")
p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
p.add_run("提交前请补全个人信息，并在 MySQL 服务启动后运行工程生成执行记录。")

doc.add_page_break()

def h1(text): doc.add_paragraph(text, style="Heading 1")
def h2(text): doc.add_paragraph(text, style="Heading 2")
def para(text, bold_lead=None):
    p = doc.add_paragraph()
    if bold_lead and text.startswith(bold_lead):
        p.add_run(bold_lead).bold = True
        p.add_run(text[len(bold_lead):])
    else: p.add_run(text)
    return p
def code(lines):
    for line in lines.strip("\n").splitlines():
        p = doc.add_paragraph()
        p.paragraph_format.left_indent = Inches(0.25)
        p.paragraph_format.space_after = Pt(0)
        r = p.add_run(line)
        r.font.name = "Menlo"; r._element.rPr.rFonts.set(qn("w:eastAsia"), "Hiragino Sans GB")
        r.font.size = Pt(8.5)

h1("一 实验目的")
para("使用 MySQL 8.0 完成银行数据库模式定义、数据维护、索引、基础与复杂查询、连接、视图和触发器操作；理解关系模型约束、集合语义、除法查询及 MySQL 与 Transact-SQL 的方言差异。")
h1("二 实验环境")
env = doc.add_table(rows=5, cols=2); env.style = "Table Grid"
rows = [("操作系统","macOS arm64"),("数据库","MySQL Community 8.0.46"),("存储引擎","InnoDB"),("实验数据库","exp1_bank"),("工程入口","exp1/run_experiment.sh")]
for i,(a,b) in enumerate(rows): env.cell(i,0).text=a; env.cell(i,1).text=b
para("当前机器已安装 MySQL 8.0.46 客户端和服务器程序，但系统 MySQL 服务未启动。隔离实例初始化时服务器进程异常退出（signal 11），因此报告不把预期结果冒充为实测结果。启动系统 MySQL 服务后运行工程入口即可生成执行记录和自动核验记录。")
h1("三 数据库设计")
para("实验建立 branch、customer、account、loan、depositor、borrower 六个业务表，以及触发器审计表 account_audit。各表均使用 InnoDB；主键、外键、非空约束和金额非负检查共同保证数据完整性。")
design = doc.add_table(rows=1, cols=3); design.style="Table Grid"
for j,t in enumerate(["表", "主键", "作用"]): design.cell(0,j).text=t
for row in [("branch","branch_name","支行"),("customer","customer_name","客户"),("account","account_number","账户"),("loan","loan_number","贷款"),("depositor","联合主键","存款关系"),("borrower","联合主键","借款关系"),("account_audit","audit_id","余额审计")]:
    cells=design.add_row().cells
    for j,v in enumerate(row): cells[j].text=v
para("InnoDB 按主键聚集组织数据，因此 account(account_number) 主键承担聚集索引作用。另在账户支行、贷款支行和账户余额字段建立二级 B-tree 索引，并执行一次余额索引的删除与重建。")
h1("四 实验内容和步骤")
steps = ["执行 01_schema.sql 重建数据库、基本表、约束和索引。","执行 02_data.sql，在事务内装载 8 个支行、13 个客户、7 个账户、8 笔贷款和关系数据。","执行 03_dml.sql，完成插入、更新、删除并回滚。","执行 04_queries.sql，完成基础、集合、聚集、复杂和连接查询。","执行 05_views_triggers.sql，创建三个视图和余额审计触发器。","执行 verify.sql，核对记录数和数据库对象数量。"]
for i,s in enumerate(steps,1): para(f"{i}. {s}")

h1("五 关键 SQL 与分析")
h2("复杂查询")
para("“找出在 Brooklyn 的所有支行都有账户的客户”采用双重 NOT EXISTS 表达关系除法：不存在某个 Brooklyn 支行，使该客户在该支行不存在账户。")
code("""SELECT DISTINCT d.customer_name
FROM depositor d
WHERE NOT EXISTS (
  SELECT 1 FROM branch br
  WHERE br.branch_city = 'Brooklyn'
    AND NOT EXISTS (
      SELECT 1 FROM depositor d2
      JOIN account a2 ON a2.account_number = d2.account_number
      WHERE d2.customer_name = d.customer_name
        AND a2.branch_name = br.branch_name
    )
);""")
h2("视图与触发器")
para("customer1 汇总账户客户与支行；all_customer 使用 UNION 汇总存款与贷款客户；loan_view 演示视图列重命名。trg_account_balance_audit 在账户余额更新后写入旧值、新值和时间，并使用 MySQL 空安全等于运算符 <=> 判断值是否变化。")
h2("方言差异")
diffs = [("聚集索引","MySQL 不支持 CREATE CLUSTERED INDEX；InnoDB 主键天然为聚集索引。"),("全外连接","MySQL 8.0 不支持 FULL OUTER JOIN；用左连接和右连接的 UNION ALL 模拟。"),("查询建表","SQL Server 的 SELECT INTO 改为 CREATE TABLE AS SELECT。"),("触发器","使用 DELIMITER 临时修改语句终止符。")]
t=doc.add_table(rows=1,cols=2); t.style="Table Grid"; t.cell(0,0).text="项目"; t.cell(0,1).text="处理"
for a,b in diffs: c=t.add_row().cells; c[0].text=a; c[1].text=b
h1("六 结果与核验")
para("运行 ./run_experiment.sh 后生成 experiment_output.txt 和 verification.txt。核验期望为：7 个基本表、8 个支行、13 个客户、7 个账户、8 笔贷款、7 条存款关系、7 条借款关系、3 个视图、1 个触发器、3 个命名索引和 6 个外键。只有全部实际值等于期望值，脚本才输出 ALL CHECKS PASSED。")
status=doc.add_table(rows=1,cols=3); status.style="Table Grid"
for j,v in enumerate(["核验项","期望","当前状态"]): status.cell(0,j).text=v
for row in [("SQL 工程文件","完整","已完成"),("Shell 入口语法","无错误","已通过"),("MySQL 服务连接","可连接","待启动服务"),("SQL 实际执行","全部成功","待服务启动后运行"),("自动核验","全部相等","待服务启动后运行")]:
    c=status.add_row().cells
    for j,v in enumerate(row): c[j].text=v
h1("七 问题分析与结论")
para("本次工程已完成 MySQL 版 SQL 脚本、可重复运行入口和自动核验逻辑。实施中发现本机 MySQL 客户端可用，但系统服务未启动；以普通用户初始化隔离实例时，mysqld 8.0.46 在启动组件阶段发生 signal 11。该问题属于运行环境。应从系统设置启动已安装的 MySQL 服务，或修复服务器后再运行入口脚本。")
para("从设计上看，主外键和检查约束能够阻止孤立关系及负金额；事务使 DML 演示不污染基准数据；视图复用连接逻辑；触发器提供余额变更审计。启动服务并通过自动核验后，即可形成最终实验执行证据。")

for section in doc.sections:
    footer = section.footer.paragraphs[0]
    footer.alignment = WD_ALIGN_PARAGRAPH.CENTER
    footer.add_run("数据库课程实验报告 SQL 实验")

doc.save(OUT)
print(OUT)
