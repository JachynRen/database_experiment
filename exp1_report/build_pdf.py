from pathlib import Path
from reportlab.lib import colors
from reportlab.lib.enums import TA_CENTER
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.lib.units import mm
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.platypus import (SimpleDocTemplate, Paragraph, Spacer, Table, TableStyle,
                               PageBreak, Preformatted, KeepTogether)

ROOT = Path(__file__).resolve().parent
OUT = ROOT / "数据库课程实验报告_SQL实验.pdf"
FONT = "/System/Library/Fonts/Supplemental/Arial Unicode.ttf"
pdfmetrics.registerFont(TTFont("CJK", FONT))

styles = getSampleStyleSheet()
body = ParagraphStyle("CJKBody", parent=styles["BodyText"], fontName="CJK", fontSize=10.5,
                      leading=17, spaceAfter=7, textColor=colors.black)
title = ParagraphStyle("CJKTitle", parent=styles["Title"], fontName="CJK", fontSize=22,
                       leading=28, alignment=TA_CENTER, textColor=colors.black, spaceAfter=12)
subtitle = ParagraphStyle("CJKSubtitle", parent=body, fontSize=13, leading=20,
                          alignment=TA_CENTER, spaceAfter=22)
h1 = ParagraphStyle("CJKH1", parent=styles["Heading1"], fontName="CJK", fontSize=15,
                    leading=22, textColor=colors.black, spaceBefore=10, spaceAfter=7)
h2 = ParagraphStyle("CJKH2", parent=styles["Heading2"], fontName="CJK", fontSize=12,
                    leading=18, textColor=colors.black, spaceBefore=8, spaceAfter=5)
code = ParagraphStyle("Code", parent=body, fontName="Courier", fontSize=7.7, leading=10,
                      leftIndent=8*mm, spaceBefore=4, spaceAfter=8)
small = ParagraphStyle("Small", parent=body, fontSize=9, leading=13)

def P(text, style=body): return Paragraph(text, style)
def T(data, widths, header=True):
    table = Table(data, colWidths=widths, repeatRows=1 if header else 0, hAlign="LEFT")
    cmds = [("FONTNAME",(0,0),(-1,-1),"CJK"),("FONTSIZE",(0,0),(-1,-1),9),
            ("LEADING",(0,0),(-1,-1),13),("GRID",(0,0),(-1,-1),0.5,colors.HexColor("#D9D9D9")),
            ("VALIGN",(0,0),(-1,-1),"MIDDLE"),("LEFTPADDING",(0,0),(-1,-1),6),
            ("RIGHTPADDING",(0,0),(-1,-1),6),("TOPPADDING",(0,0),(-1,-1),5),
            ("BOTTOMPADDING",(0,0),(-1,-1),5)]
    if header:
        cmds += [("BACKGROUND",(0,0),(-1,0),colors.HexColor("#244A73")),
                 ("TEXTCOLOR",(0,0),(-1,0),colors.white)]
    table.setStyle(TableStyle(cmds)); return table

def footer(canvas, doc):
    canvas.saveState(); canvas.setFont("CJK", 8); canvas.setFillColor(colors.HexColor("#555555"))
    canvas.drawCentredString(A4[0]/2, 12*mm, f"数据库课程实验报告 SQL 实验    {doc.page}")
    canvas.restoreState()

story = [P("数据库课程实验报告 SQL 实验", title), P("MySQL 8.0 银行数据库", subtitle), Spacer(1,8*mm)]
info = [[P("姓名",small),P("待填写",small)],[P("学号",small),P("待填写",small)],
        [P("专业",small),P("待填写",small)],[P("年级",small),P("待填写",small)],
        [P("院系",small),P("待填写",small)],[P("电子邮箱",small),P("待填写",small)]]
story += [T(info,[40*mm,120*mm],header=False), Spacer(1,10*mm),
          P("提交前请补全个人信息，并在 MySQL 服务启动后运行工程生成执行记录。", subtitle), PageBreak()]

story += [P("一 实验目的",h1), P("使用 MySQL 8.0 完成银行数据库模式定义、数据维护、索引、基础与复杂查询、连接、视图和触发器操作；理解关系模型约束、集合语义、除法查询及 MySQL 与 Transact-SQL 的方言差异。"),
          P("二 实验环境",h1)]
env = [[P("项目",small),P("配置",small)],[P("操作系统",small),P("macOS arm64",small)],
       [P("数据库",small),P("MySQL Community 8.0.46",small)],[P("存储引擎",small),P("InnoDB",small)],
       [P("实验数据库",small),P("exp1_bank",small)],[P("工程入口",small),P("exp1/run_experiment.sh",small)]]
story += [T(env,[42*mm,118*mm]), P("当前机器已安装 MySQL 8.0.46 客户端和服务器程序，但系统 MySQL 服务未启动。隔离实例初始化时服务器进程异常退出（signal 11），因此报告不把预期结果冒充为实测结果。启动系统 MySQL 服务后运行工程入口即可生成执行记录和自动核验记录。"),
          P("三 数据库设计",h1), P("实验建立 branch、customer、account、loan、depositor、borrower 六个业务表，以及触发器审计表 account_audit。各表均使用 InnoDB；主键、外键、非空约束和金额非负检查共同保证数据完整性。")]
design = [[P("表",small),P("主键",small),P("作用",small)]] + [[P(a,small),P(b,small),P(c,small)] for a,b,c in [
    ("branch","branch_name","支行"),("customer","customer_name","客户"),("account","account_number","账户"),
    ("loan","loan_number","贷款"),("depositor","联合主键","存款关系"),("borrower","联合主键","借款关系"),
    ("account_audit","audit_id","余额审计")]]
story += [T(design,[45*mm,62*mm,53*mm]), P("InnoDB 按主键聚集组织数据，因此 account(account_number) 主键承担聚集索引作用。另在账户支行、贷款支行和账户余额字段建立二级 B-tree 索引，并执行一次余额索引的删除与重建。"), P("四 实验内容和步骤",h1)]
for i,s in enumerate(["执行 01_schema.sql 重建数据库、基本表、约束和索引。","执行 02_data.sql，在事务内装载 8 个支行、13 个客户、7 个账户、8 笔贷款和关系数据。","执行 03_dml.sql，完成插入、更新、删除并回滚。","执行 04_queries.sql，完成基础、集合、聚集、复杂和连接查询。","执行 05_views_triggers.sql，创建三个视图和余额审计触发器。","执行 verify.sql，核对记录数和数据库对象数量。"],1): story.append(P(f"{i}. {s}"))

story += [P("五 关键 SQL 与分析",h1), P("复杂查询",h2),
          P("“找出在 Brooklyn 的所有支行都有账户的客户”采用双重 NOT EXISTS 表达关系除法：不存在某个 Brooklyn 支行，使该客户在该支行不存在账户。"),
          Preformatted("""SELECT DISTINCT d.customer_name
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
);""", code), P("视图与触发器",h2),
          P("customer1 汇总账户客户与支行；all_customer 使用 UNION 汇总存款与贷款客户；loan_view 演示视图列重命名。trg_account_balance_audit 在账户余额更新后写入旧值、新值和时间，并使用 MySQL 空安全等于运算符 &lt;=&gt; 判断值是否变化。"), P("方言差异",h2)]
diffs = [[P("项目",small),P("处理",small)]] + [[P(a,small),P(b,small)] for a,b in [
    ("聚集索引","MySQL 不支持 CREATE CLUSTERED INDEX；InnoDB 主键天然为聚集索引。"),
    ("全外连接","MySQL 8.0 不支持 FULL OUTER JOIN；用左连接和右连接的 UNION ALL 模拟。"),
    ("查询建表","SQL Server 的 SELECT INTO 改为 CREATE TABLE AS SELECT。"),
    ("触发器","使用 DELIMITER 临时修改语句终止符。")]]
story += [T(diffs,[38*mm,122*mm]), P("六 结果与核验",h1),
          P("运行 ./run_experiment.sh 后生成 experiment_output.txt 和 verification.txt。核验期望为：7 个基本表、8 个支行、13 个客户、7 个账户、8 笔贷款、7 条存款关系、7 条借款关系、3 个视图、1 个触发器、3 个命名索引和 6 个外键。只有全部实际值等于期望值，脚本才输出 ALL CHECKS PASSED。")]
status = [[P("核验项",small),P("期望",small),P("当前状态",small)]] + [[P(a,small),P(b,small),P(c,small)] for a,b,c in [
    ("SQL 工程文件","完整","已完成"),("Shell 入口语法","无错误","已通过"),
    ("MySQL 服务连接","可连接","待启动服务"),("SQL 实际执行","全部成功","待服务启动后运行"),
    ("自动核验","全部相等","待服务启动后运行")]]
story += [T(status,[48*mm,45*mm,67*mm]), P("七 问题分析与结论",h1),
          P("本次工程已完成 MySQL 版 SQL 脚本、可重复运行入口和自动核验逻辑。实施中发现本机 MySQL 客户端可用，但系统服务未启动；以普通用户初始化隔离实例时，mysqld 8.0.46 在启动组件阶段发生 signal 11。该问题属于运行环境。应从系统设置启动已安装的 MySQL 服务，或修复服务器后再运行入口脚本。"),
          P("从设计上看，主外键和检查约束能够阻止孤立关系及负金额；事务使 DML 演示不污染基准数据；视图复用连接逻辑；触发器提供余额变更审计。启动服务并通过自动核验后，即可形成最终实验执行证据。")]

doc = SimpleDocTemplate(str(OUT), pagesize=A4, rightMargin=20*mm, leftMargin=20*mm,
                        topMargin=18*mm, bottomMargin=20*mm, title="数据库课程实验报告 SQL 实验")
doc.build(story, onFirstPage=footer, onLaterPages=footer)
print(OUT)
