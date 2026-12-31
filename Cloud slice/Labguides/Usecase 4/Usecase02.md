## Lab 04: Create and customize a Fabric app with Power BI Desktop for Apps"


*Land Caldova's hospital pharmacy data in OneLake, model it once in a Direct Lake semantic model, and turn it into a custom Fabric app by describing it in plain language.*

| **Item**       | **Details**                                                                                                                           |
|:---------------|:--------------------------------------------------------------------------------------------------------------------------------------|
| Products       | Microsoft Fabric (lakehouse, OneLake, Direct Lake semantic model, Fabric Apps), Power BI Desktop, Power BI Desktop for Apps (preview) |
| Level          | Intermediate                                                                                                                          |
| Approach       | Fabric portal (lakehouse, web modeling) + Power BI Desktop + Power BI Desktop for Apps (chat, Edit mode, VS Code). No code to write.  |
| What you build | **Caldova Pharmacy Pulse**, a hospital pharmacy performance app for Caldova's regional account managers, published as a Fabric app    |

## Scenario

**Caldova Pharmaceuticals** manufactures biologics, vaccines, insulin pens, and oral medicines, and supplies **12 hospital pharmacies** in four European regions: North, Central, South, and East. Every Monday, Caldova's four **regional account managers** review the previous week. Which hospital pharmacies are behind their sales target? Which product categories cause the gap? Is the new partner pharmacy in Lisbon ramping up? Did the flu vaccination campaign land?

Today, they get a 9-page Power BI report built on a spreadsheet export. The managers want **one screen** that shows where to act, a **watch list** of the pharmacies that need a call, and a **site detail** view they can open in the meeting. The data team wants the opposite of another copy: the data stored **once in OneLake**, the definitions of *Total Sales*, *Sales Target*, and *Gross Margin* defined **once in a semantic model**, and every app and report reading from that model.

You are a Power BI developer in Caldova's commercial finance team. You know the data, but you don't write web code. In this lab, you build the whole chain in Microsoft Fabric and finish with a custom **Fabric app** that you create by describing it in plain language.

**Note:** The Caldova data in this lab is **synthetic** and for training only.

## Introduction

**Power BI Desktop for Apps** (preview) is a separate application that you open from Power BI Desktop. It creates custom **Fabric apps** through conversation: you describe who the app is for and what they need, and an agent (powered by GitHub Copilot) generates the app. You preview and refine it locally, and then publish it to a Fabric workspace.

Power BI Desktop for Apps doesn't create a new kind of app. It creates a **Fabric app** from the Fabric Apps (Rayfin) **data app template**, and connects it to a semantic model with a **semantic model connector**. It's the same app that you can build with the Rayfin CLI, without setting up the SDK and CLI developer workflow.

**How the lab connects to Microsoft Fabric**

![](./media/image1.png){width="5.833333333333333in" height="1.5297867454068241in"}

Caldova Pharmacy Pulse architecture

| **Fabric item or tool**                               | **What it does**                                                                                     | **Ex.** |
|:------------------------------------------------------|:-----------------------------------------------------------------------------------------------------|:--------|
| Lakehouse **CaldovaPharmacyLH** in OneLake            | Stores the five Caldova tables once, as Delta tables                                                 | 2       |
| Semantic model **CaldovaPharmacyPulse** (Direct Lake) | Reads the Delta tables in place, and holds the relationships and the 10 business measures            | 3       |
| Web modeling in the Fabric portal                     | Edits the semantic model directly in the workspace: relationships, date table, measures, and formats | 3       |
| Power BI Desktop for Apps                             | Connects to the semantic model with **Get data**, and generates and previews the app                 | 4, 5    |
| Fabric app **Caldova Pharmacy Pulse**                 | The published app item in the same workspace, which queries the semantic model live                  | 6       |
| Regional account managers                             | Open the app in Fabric with their own permissions                                                    | 6       |

**Two ways to build the same Fabric app**

In Lab 4, you built a data app with the Rayfin CLI. In this lab, Power BI Desktop for Apps does the same work for you:

| **Task**                   | **Rayfin CLI (developer path)**                             | **Power BI Desktop for Apps (this lab)**    |
|:---------------------------|:------------------------------------------------------------|:--------------------------------------------|
| Create the project         | npm create \@microsoft/rayfin@latest -- --template dataapp  | Describe the app in chat                    |
| Connect the semantic model | npx rayfin connector add --type fabric-semanticmodel        | **Get data**, and select the semantic model |
| Build the user interface   | A coding agent (GitHub Copilot, Claude Code) edits the code | The built-in agent, and **Edit** mode       |
| Run it locally             | npm run dev                                                 | The app pane (local preview)                |
| Deploy to Fabric           | npx rayfin up                                               | **Publish**                                 |
| Result                     | A **Fabric app** item in the workspace                      | The same **Fabric app** item                |

## Objectives

After completing this lab, you will be able to:

-   Load files into a Fabric lakehouse as Delta tables, and check them with the SQL analytics endpoint
-   Create a Direct Lake semantic model and edit it in the Fabric portal: relationships, a date table, and measures
-   Create a Fabric app from the semantic model by describing it in Power BI Desktop for Apps
-   Customize the app in chat and in Edit mode, and explain how it connects to Fabric through the semantic model connector
-   Run a security review of the generated app before you share it
-   Publish the app to the Fabric workspace, update it, and explain which permissions users need on the app, the semantic model, and the lakehouse

**What you will do**

| **Exercise**                                      | **Outcome**                                                                                   |
|:--------------------------------------------------|:----------------------------------------------------------------------------------------------|
| 1\. Prepare the environment                       | Fabric workspace created, preview feature on, Power BI Desktop signed in                      |
| 2\. Land the Caldova data in OneLake              | Lakehouse with five Delta tables, checked with T-SQL                                          |
| 3\. Build the Direct Lake semantic model          | CaldovaPharmacyPulse model with relationships, a date table, and 10 formatted measures        |
| 4\. Create the app with Power BI Desktop for Apps | First version of Caldova Pharmacy Pulse, with a site detail view and a watch list             |
| 5\. Customize the app and look inside it          | Conditional colors and design changes, the Fabric connection explained, and a security review |
| 6\. Validate, publish, and govern                 | Numbers checked, four stories found, the app published and updated, and access understood     |
| 7\. Clean up                                      | Workspace and local project removed                                                           |

**Data model**

| **Table** | **Rows** | **Key columns**                                                    |
|:----------|:---------|:-------------------------------------------------------------------|
| Sites     | 12       | SiteID, SiteName, City, Country, Region, SiteType, OpenDate        |
| Products  | 36       | ProductID, ProductName, Category, UnitPrice, UnitCost              |
| Calendar  | 182      | Date (1 June to 29 November 2026), YearMonth, WeekStart, MonthName |
| Sales     | 53,498   | Date, SiteID, ProductID, Units, SalesAmount, CostAmount            |
| Targets   | 2,092    | Date, SiteID, SalesTarget                                          |

**Sales** and **Targets** are fact tables. Both relate to **Sites** (on SiteID) and **Calendar** (on Date). **Sales** also relates to **Products** (on ProductID). Products belong to six categories: Biologics, Vaccines, Insulin, Oral medicines, Anti-infectives, and Respiratory. Amounts are in euros (EUR).

**Prerequisites**

This lab runs in a prepared lab environment. If you use your own environment, you need:

-   Windows 11 and Power BI Desktop November 2026 or later
-   A work account that can create items in a workspace on **Fabric capacity**
-   A GitHub account with a **GitHub Copilot license**
-   The Fabric tenant setting **Users can use Power BI Desktop for Apps** enabled for your account (it's on by default)

**Note:** Power BI Desktop for Apps is a preview feature. If a label differs slightly from this guide, follow what the application shows.

## Exercise 1: Prepare the environment

### Task 1: Check the lab files

1.  Sign in to the lab VM with the following credentials:

| **Username**              | **+++@lab.CloudPortalCredential(User1).Username+++**    |
|:--------------------------|:--------------------------------------------------------|
| **Password**              | **+++@lab.CloudPortalCredential(User1).Password+++**    |
| **Temporary Access Pass** | **+++@lab.CloudPortalCredential(User1).AccessToken+++** |

2.  Open File Explorer and go to **C:\\LabFiles\\Lab05**. Verify that it contains:
    -   **Data**, with five Parquet files: **calendar.parquet**, **products.parquet**, **sales.parquet**, **sites.parquet**, and **targets.parquet**
    -   **Reference-CSV** (the same data as CSV, for reference only)
    -   **verify-queries.sql**, **measures.dax**, **app-prompts.txt**, and **expected-results.md**
    -   An empty **Apps** folder for the app project

### Task 2: Create a Fabric workspace

1.  Open Microsoft Edge, go to +++https://app.fabric.microsoft.com/+++, and sign in with your lab account.

2.  Select **Workspaces** \> **+ New workspace**.

    ![](./media/image2.png){width="5.833333333333333in" height="3.8695680227471567in"}

3.  Enter +++Caldova-PharmacyPulse-@lab.LabInstance.Id+++ as the **Name**, and expand **Advanced**.

    ![](./media/image3.png){width="4.215495406824147in" height="4.2293853893263345in"}

4.  Under **License mode**, select **Fabric**, verify that a capacity is selected, and select **Apply**.

> ![](./media/image4.png){width="4.465508530183727in" height="3.9932622484689415in"}

    **Note:** Every Fabric item in this lab (the lakehouse, the semantic model, and the app) is created in this workspace. Fabric apps need a workspace on Fabric capacity.

### Task 3: Turn on Power BI Desktop for Apps

1.  Open **Power BI Desktop** from the Start menu. If a sign-in dialog appears, close it for now.

    ![](./media/image5.png){width="5.833333333333333in" height="2.8680555555555554in"}

2.  On the start page, select **Options and settings** \> **Options**.

    ![](./media/image6.png){width="5.115073272090989in" height="4.4959076990376206in"}

3.  Under **GLOBAL**, select **Preview features**. Select the **Power BI Desktop for Apps** check box, and select **OK**.

    ![](./media/image7.png){width="5.833333333333333in" height="3.6059470691163606in"}

4.  If Power BI Desktop asks you to restart, close and reopen it.

5.  At the top right, select **Sign in**.

    ![](./media/image8.png){width="5.833333333333333in" height="2.214297900262467in"}

6.  In the **Enter your email address** dialog, enter your lab username, +++@lab.CloudPortalCredential(User1).Username+++, and select **Continue**.

    ![](./media/image9.png){width="5.187766841644795in" height="2.9237609361329833in"}

7.  In the Microsoft sign-in window, check the username, and select **Next**.

    ![](./media/image10.png){width="5.194711286089239in" height="4.569679571303587in"}

8.  Enter the Temporary Access Pass, +++@lab.CloudPortalCredential(User1).AccessToken+++, and select **Sign in**.

    ![](./media/image11.png){width="5.1322080052493435in" height="3.8751990376202974in"}

9.  If you're asked **Sign in to all apps and websites on this device?**, select **Yes**.

    ![](./media/image12.png){width="5.833333333333333in" height="4.509970472440945in"}

10. Verify that the **Home** ribbon now shows **New report app** in the **Power BI Desktop For Apps** group. Close Power BI Desktop.

    ![](./media/image13.png){width="6.828085083114611in" height="3.3897309711286088in"}

## Exercise 2: Land the Caldova data in OneLake

In this exercise, you create a lakehouse and load the five Caldova tables into OneLake as Delta tables. Everything you build later reads these tables in place.

### Task 1: Create the lakehouse

1.  In the Fabric portal, open the workspace **Caldova-PharmacyPulse-@lab.LabInstance.Id**.

2.  Select **+ New item**, search for +++Lakehouse+++, and select **Lakehouse**.

    ![](./media/image14.png){width="5.833333333333333in" height="1.7200853018372704in"}

3.  Enter +++CaldovaPharmacyLH+++ as the **Name**. Leave the other options as they are, and select **Create**.

    ![](./media/image15.png){width="5.354442257217848in" height="2.8612576552930884in"}

4.  The lakehouse opens. In the **Explorer** pane, verify that it has two folders: **Tables** (Delta tables) and **Files** (any files).

    ![](./media/image16.png){width="6.397321741032371in" height="2.924291338582677in"}

### Task 2: Upload the Parquet files

1.  In the **Explorer** pane, select the **...** (More options) next to **Files**, and select **Upload** \> **Upload files**.

    ![](./media/image17.png){width="5.833333333333333in" height="3.3099179790026247in"}

2.  In the **Upload files** pane, select the folder icon.

    ![](./media/image18.png){width="5.548896544181977in" height="2.1737226596675416in"}

3.  Go to **C:\\LabFiles\\Lab05\\Data**, select all five **.parquet** files, and select **Open**.

    ![](./media/image19.png){width="5.833333333333333in" height="3.77172353455818in"}

4.  Select **Upload**. Wait until the five uploads show as complete, and close the pane.

    ![](./media/image20.png){width="5.833333333333333in" height="2.2471587926509184in"}

    ![](./media/image21.png){width="4.340620078740158in" height="4.215610236220472in"}

5.  Select **Files**. Verify that the five files are listed.

    ![](./media/image22.png){width="5.833333333333333in" height="3.1366622922134733in"}

### Task 3: Load the files to Delta tables

1.  In the **Files** list, select the **...** next to **sales.parquet**, and select **Load to tables** \> **New table**.

    ![](./media/image23.png){width="5.833333333333333in" height="3.0325853018372704in"}

2.  In the **Load file to new table** dialog, keep the table name **sales** and the schema **dbo**, and select **Load**.

    ![](./media/image24.png){width="5.833333333333333in" height="2.7195024059492563in"}

    ![](./media/image25.png){width="5.833333333333333in" height="2.494746281714786in"}

3.  Repeat steps 1 and 2 for **sites.parquet**, **products.parquet**, **calendar.parquet**, and **targets.parquet**. Keep the default table names: **sites**, **products**, **calendar**, and **targets**.

    ![](./media/image26.png){width="5.833333333333333in" height="3.0631222659667543in"}

    ![](./media/image27.png){width="5.833333333333333in" height="2.6688003062117236in"}

4.  In the **Explorer** pane, select the **...** next to **Tables**, select **Refresh**, and expand **Tables** \> **dbo**. Verify that it lists the five tables.

    ![](./media/image28.png){width="5.833333333333333in" height="3.1260673665791776in"}

5.  Select the **sales** table, and verify that the preview shows the columns **Date**, **SiteID**, **ProductID**, **Units**, **SalesAmount**, and **CostAmount**.

    ![](./media/image29.png){width="5.833333333333333in" height="2.9715091863517062in"}

    **Note:** Fabric only accepts lowercase names for new Delta tables. You keep these names in the semantic model: DAX isn't case-sensitive, so **Sales\[SalesAmount\]** and **sales\[SalesAmount\]** mean the same column. The Parquet files already carry the data types (date, whole number, decimal), so you don't need to change any column type.

### Task 4: Check the data with the SQL analytics endpoint

1.  At the top right of the lakehouse, open the **Lakehouse** list and select **SQL analytics endpoint**.

    ![](./media/image30.png){width="5.833333333333333in" height="2.047898075240595in"}

2.  Select **New SQL query**.

    ![](./media/image31.png){width="5.833333333333333in" height="3.0755872703412073in"}

3.  Open **C:\\LabFiles\\Lab05\\verify-queries.sql** in Notepad, copy all the text, paste it into the query editor, and select **Run**.

    ![](./media/image32.png){width="5.833333333333333in" height="2.849981408573928in"}

    ![](./media/image33.png){width="5.833333333333333in" height="3.141648075240595in"}

4.  Verify the results:

    -   Row counts: **calendar** 182, **products** 36, **sales** 53498, **sites** 12, **targets** 2092
    -   Totals: **total_sales** 7184452.00, **total_cost** 4178197.46, **units** 163364, **sales_target** 7469160.09

    ![](./media/image34.png){width="5.833333333333333in" height="3.074963910761155in"}

**Note:** The SQL analytics endpoint reads the same Delta tables in OneLake. You didn't copy any data. Keep these totals: the semantic model and the app must show the same numbers.

## Exercise 3: Build the Direct Lake semantic model

In this exercise, you create the **CaldovaPharmacyPulse** semantic model on the lakehouse, and then edit it in the Fabric portal (web modeling) to add relationships, a date table, and the business measures. Every change is saved directly to the semantic model in your workspace.

### Task 1: Create the semantic model from the lakehouse

1.  Open the **SQL analytics endpoint** list at the top right, and select **Lakehouse** to go back to the lakehouse view.

2.  On the **Home** ribbon, select **New semantic model**.

    ![](./media/image35.png){width="5.833333333333333in" height="3.5280446194225723in"}

3.  In the **New semantic model** pane, enter +++**CaldovaPharmacyPulse**+++ as the **Direct Lake semantic model name**, and verify that the **Workspace** is **Caldova-PharmacyPulse-@lab.LabInstance.Id**.

4.  Select the **dbo** check box to select all five tables, and select **Confirm**.

    ![](./media/image36.png){width="4.194659886264217in" height="6.236431539807524in"}

5.  The semantic model opens in web modeling in a new browser tab, in **Editing** mode, with the five tables in **Model view**. If nothing opens, allow pop-ups for the Fabric portal, open the workspace, select the **...** next to **CaldovaPharmacyPulse** (semantic model), and select **Open data model**.

    ![](./media/image37.png){width="5.833333333333333in" height="3.0924136045494315in"}

    **Note:** This model uses **Direct Lake** storage mode. It reads the Delta tables directly from OneLake when a query needs them: there's no import, no scheduled refresh, and no second copy of the data.

    **Important:** Check that the button at the top right shows **Editing**. If it shows **Viewing**, select it and switch to **Editing**.

### Task 2: Create the relationships

1.  On the **Home** ribbon, select **Manage relationships**.

    ![](./media/image38.png){width="5.833333333333333in" height="2.8873753280839893in"}

2.  In the **Manage relationships** pane, select **+ New relationship**.

    ![](./media/image39.png){width="5.1386942257217845in" height="3.9413123359580053in"}

3.  Create the first relationship:

    -   **From table**: select **sales**, and select the **SiteID** column.
    -   **To table**: select **sites**, and select the **SiteID** column.
    -   Verify that **Cardinality** is **Many to one (\*:1)** and **Cross-filter direction** is **Single**, and select **Save**.

    ![](./media/image40.png){width="4.3651334208223975in" height="3.7151181102362205in"}

4.  The relationship appears in the list. Select **+ New relationship** again.

    ![](./media/image41.png){width="5.032012248468941in" height="4.398709536307962in"}

5.  Create the second relationship from **sales** \[**ProductID**\] to **products** \[**ProductID**\], **Many to one (\*:1)**, **Single**, and select **Save**.

    ![](./media/image42.png){width="4.999695975503062in" height="5.1018525809273845in"}

6.  Select **+ New relationship**, and create the third relationship from **sales** \[**Date**\] to **calendar** \[**Date**\] in the same way.

    ![](./media/image43.png){width="5.833333333333333in" height="5.128472222222222in"}

    ![](./media/image44.png){width="5.715571959755031in" height="5.923915135608049in"}

7.  Create the last two relationships in the same way:

| **From table (many)** | **To table (one)** |
|:----------------------|:-------------------|
| targets\[SiteID\]     | sites\[SiteID\]    |
| targets\[Date\]       | calendar\[Date\]   |

8.  Verify that the **Manage relationships** pane lists five active relationships, and select **Close**. Model view shows five relationship lines.

    ![](./media/image45.png){width="5.833333333333333in" height="3.0182513123359582in"}

### Task 3: Mark the calendar table as a date table

1.  On the **calendar** table card, select the **...** (More options) in the header, and select **Mark as date table**.

    ![](./media/image46.png){width="5.833333333333333in" height="3.5554658792650917in"}

2.  In the **Mark as a date table** pane, set **Mark as a date table** to **On**, select **Date** in **Choose a date column**, wait for **Validated successfully**, and select **Save**.

    ![](./media/image47.png){width="5.833333333333333in" height="4.738959973753281in"}

### Task 4: Add the measures with DAX query view

1.  At the bottom of web modeling, select **DAX query view**.

    ![](./media/image48.png){width="6.5in" height="4.024305555555555in"}

2.  In File Explorer, open **C:\\LabFiles\\Lab05\\measures.dax** in Notepad. Press **Ctrl + A** and **Ctrl + C**.

    ![](./media/image49.png){width="5.833333333333333in" height="3.454504593175853in"}

3.  Select inside the DAX query editor, press **Ctrl + A**, and press **Ctrl + V** to paste the script.

4.  On the command bar, select **Run**.

    ![](./media/image50.png){width="6.5in" height="4.113888888888889in"}

5.  In the **Results** grid, verify the values (not yet formatted): **Total Sales** 7184452, **Sales Target** 7469160.09, **Target Attainment %** 0.96, **Gross Margin %** 0.42, **Units Supplied** 163364, and **Active Sites** 12. These are the same totals that the SQL analytics endpoint showed.

    ![](./media/image51.png){width="6.5in" height="4.138194444444444in"}

6.  The 10 measures exist only in the query so far. Save them to the semantic model: on the command bar, select **Update model with changes (10)**. If a confirmation appears, confirm it.

> ![](./media/image52.png){width="6.5in" height="3.8958333333333335in"}
>
> ![](./media/image53.png){width="3.2084984689413822in" height="1.8334273840769904in"}
>
> ![](./media/image54.png){width="6.5in" height="3.777083333333333in"}
>
> ![](./media/image55.png){width="3.1459951881014874in" height="1.666751968503937in"}

    **Tip:** You can also save one measure at a time: select the small grey link **Update model: Add new measure** that appears just above each **MEASURE** line.

    ![](./media/image56.png){width="6.5in" height="3.097916666666667in"}

7.  In the **Data** pane, expand **sales**. Verify that it lists 10 measures with a calculator icon: **Active Sites**, **Average Price per Unit**, **Gross Margin**, **Gross Margin %**, **Sales Target**, **Target Attainment %**, **Target Gap**, **Total Cost**, **Total Sales**, and **Units Supplied**.

> ![](./media/image57.png){width="6.5in" height="2.9590277777777776in"}

    **Note:** The `///` lines in the script become the measure **descriptions**. The agent in Power BI Desktop for Apps reads these descriptions to understand what each measure means.

    **Important:** Use DAX query view in **web modeling** (or in Power BI Desktop in **live edit** mode). If you open the model in Power BI Desktop with **Connect** (a **live connection**, shown as *Connected live to the Power BI semantic model* in the status bar), DAX queries run but **Update model with changes** stays at **(0)** and the measures aren\'t saved.

### Task 5: Format the measures

1.  Select **Model view** at the bottom. In the **Data** pane, expand **sales**, and select the name **Total Sales** (select the name, not a check box).

    ![](./media/image58.png){width="6.5in" height="3.1256944444444446in"}

2.  In the **Properties** pane, expand **Formatting**. In **Format**, select **Currency**. Keep **Thousands separator** on **Yes**, set **Decimal places** to **0**, and in **Currency format**, select **€ Euro (€ 123)**.

    ![](./media/image59.png){width="5.111373578302712in" height="4.798858267716535in"}

3.  Format the other measures in the same way:

| **Measure**                                        | **Format**                                 |
|:---------------------------------------------------|:-------------------------------------------|
| Total Cost, Gross Margin, Sales Target, Target Gap | Currency, € Euro, 0 decimal places         |
| Average Price per Unit                             | Currency, € Euro, 2 decimal places         |
| Gross Margin %, Target Attainment %                | Percentage, 1 decimal place                |
| Units Supplied                                     | Whole number, with the thousands separator |
| Active Sites                                       | Whole number                               |

![](./media/image60.png){width="5.1322080052493435in" height="5.903080708661418in"}

![](./media/image61.png){width="4.098694225721784in" height="3.969910323709536in"}

![](./media/image62.png){width="5.083594706911636in" height="4.875250437445319in"}

![](./media/image63.png){width="5.09053915135608in" height="4.916919291338583in"}

![](./media/image64.png){width="5.111373578302712in" height="4.944698162729659in"}

![](./media/image65.png){width="5.111373578302712in" height="5.166932414698163in"}

![](./media/image66.png){width="5.1252635608049in" height="4.944698162729659in"}

![](./media/image67.png){width="5.083594706911636in" height="5.041925853018372in"}

![](./media/image68.png){width="5.069704724409449in" height="4.903029308836396in"}

    **Note:** The app uses these format strings. Without them, amounts show as 7184452 instead of €7,184,452.

### Task 6: Check the model

1.  Select **DAX query view**, and select **+** to open a new query tab.

    ![](./media/image69.png){width="6.5in" height="4.539583333333334in"}

2.  Paste the following query, and select **Run**:

    ```dax
    EVALUATE
    SUMMARIZECOLUMNS (
        sites[Region],
        "Total Sales", [Total Sales],
        "Sales Target", [Sales Target],
        "Target Attainment %", [Target Attainment %]
    )
    ORDER BY sites[Region]
    ```

3.  Verify the results: **Central** 92.2%, **East** 95.8%, **North** 98.2%, and **South** 99.4%. If the values are blank or the same for every region, a relationship is missing: check Task 2.

> ![](./media/image70.png){width="6.5in" height="5.0368055555555555in"}

4.  Close the web modeling tab. Changes are saved automatically to the **CaldovaPharmacyPulse** semantic model in your workspace.

    **Note:** This is the model that Power BI Desktop for Apps connects to in the next exercise.

## Exercise 4: Create the app with Power BI Desktop for Apps

In this exercise, you open Power BI Desktop for Apps, connect it to the semantic model in your workspace, and describe the app in plain language.

### Task 1: Open Power BI Desktop for Apps and sign in

1.  Open **Power BI Desktop**. On the start page, in the **New** section, select **Report app**.

    ![](./media/image71.png){width="6.5in" height="4.472222222222222in"}

2.  If you're asked to install Power BI Desktop for Apps, confirm the installation, wait until it finishes, and accept the prompt to open it.

3.  Power BI Desktop for Apps opens on the **Sign in to get started** page. Verify that the first card shows your **lab account** (Power BI). If it doesn't, select it and sign in.

4.  On the **GitHub** card, select **Sign in**. A browser page opens. Sign in with the GitHub account that has a **GitHub Copilot license**, select **Authorize** (or **Continue**), and return to Power BI Desktop for Apps when the page says that you can close it.

    ![](./media/image72.png){width="6.5in" height="4.127083333333333in"}

    ![](./media/image73.png){width="5.09053915135608in" height="5.257214566929134in"}

    ![](./media/image74.png){width="4.882194881889764in" height="3.8126957567804025in"}

    ![](./media/image75.png){width="6.5in" height="5.104166666666667in"}

5.  The start page opens with the question **What kind of app do you want to create?** and a chat box.

    ![](./media/image76.png){width="6.5in" height="3.063888888888889in"}

    **Note:** Your Power BI account gives the app access to Fabric and to the semantic model. Your GitHub account authorizes the agent that builds the app.

### Task 2: Set the project location and connect the semantic model

1.  At the top right, select **Settings** (gear icon) \> **General**. Under **Default folder location**, select **Change**, choose **C:\\LabFiles\\Lab05\\Apps**, and close **Settings**.

    ![](./media/image77.png){width="6.5in" height="2.74375in"}

    ![](./media/image78.png){width="6.5in" height="5.0875in"}

    ![](./media/image79.png){width="6.5in" height="4.9527777777777775in"}

    **Important:** OneDrive locations aren't supported for app projects. Keep the project on the local disk.

2.  In the chat box, select the folder list on the right (it shows **Fabric App 1**). Change **App name** to +++**CaldovaPharmacyPulse**+++, and verify that **Location** is **C:\\LabFiles\\Lab05\\Apps**.

> ![](./media/image80.png){width="6.5in" height="2.9409722222222223in"}

3.  In the chat box, select the **Get data** icon (the database icon at the bottom left).

> ![](./media/image81.png){width="6.5in" height="3.308333333333333in"}

4.  In the list of semantic models, select **CaldovaPharmacyPulse** in the workspace **Caldova-PharmacyPulse-@lab.LabInstance.Id**, and select **Connect**.

    ![](./media/image82.png){width="6.5in" height="2.3895833333333334in"}

5.  Verify that **CaldovaPharmacyPulse** now appears as attached in the chat box.

> ![](./media/image83.png){width="6.5in" height="4.5569444444444445in"}

    **Note:** **Get data** lists the semantic models in Fabric that you have **Build** permission on. Local models aren\'t supported: the app always works with a semantic model in a Fabric workspace.

### Task 3: Create the first version of the app

1.  Leave the tool permissions list on **Interactive** and the AI model on **Auto**.

2.  Open **C:\\LabFiles\\Lab05\\app-prompts.txt** in Notepad. Copy **PROMPT 1**, paste it into the chat box, and select the **Send** arrow.

    ![](./media/image84.png){width="6.5in" height="3.1416666666666666in"}

    ![](./media/image85.png){width="6.5in" height="3.7465277777777777in"}

3.  Watch the agent plan and build the app. This can take a few minutes. If it asks for permission to run a tool or make a change, read the request and select **Allow**.

4.  When the agent finishes, the app opens in the app pane in **View** mode. Review the **Overview** page: five KPI cards, the weekly line chart, the category bar chart, and the **Region** and **Month** filters.

    ![](./media/image86.png){width="6.5in" height="3.175in"}

5.  Verify that **Total Sales** shows **€7,184,452** and **Target Attainment %** shows **96.2%**.

6.  Select the **Sites** page. Verify that the table lists 12 hospital pharmacies, sorted from the lowest to the highest Target Attainment %, with values below 95% in red.

    ![](./media/image87.png){width="6.5in" height="3.175in"}

    ![](./media/image88.png){width="6.5in" height="3.222916666666667in"}

    **Note:** The agent creates a different layout for every learner. If something you asked for is missing, describe the gap in chat, for example +++The Sites page is missing the Gross Margin % column. Add it.+++

    **Note:** The app runs locally on your VM, but its data doesn't. Every number in the app pane comes from a DAX query that runs against the **CaldovaPharmacyPulse** semantic model in Fabric, which reads the Delta tables in the **CaldovaPharmacyLH** lakehouse.

### Task 4: Add a site detail view and a watch list

1.  Send **PROMPT 2** from app-prompts.txt (the site detail view). Wait until the agent finishes.

    ![](./media/image89.png){width="6.5in" height="2.9930555555555554in"}

2.  On the **Sites** page, select **Amstel Medical Centre Pharmacy**. Verify that the site detail panel shows its weekly sales and target, and its sales by category by month.

    ![](./media/image90.png){width="6.5in" height="3.152083333333333in"}

3.  Send **PROMPT 3** (the watch list). Wait until the agent finishes.

    ![](./media/image91.png){width="6.5in" height="3.036111111111111in"}

4.  On the **Overview** page, verify that the **Watch list** shows three hospital pharmacies. With no filters, they are **Amstel Medical Centre Pharmacy**, **Santa Luzia University Hospital Pharmacy**, and **Vistula Medical University Pharmacy**.

    ![](./media/image92.png){width="6.5in" height="3.1972222222222224in"}

    **Tip:** Make one change per prompt, and check the result before you send the next one.

## Exercise 5: Customize the app and look inside it

### Task 1: Pin an element as chat context

1.  At the top of the app pane, select **Edit**. The **Design** pane opens on the right.

    ![](./media/image93.png){width="6.5in" height="2.91875in"}

    ![](./media/image94.png){width="6.5in" height="3.972916666666667in"}

2.  Select the **Target Attainment %** KPI card, and pin it as chat context. The pinned element appears in the chat box.

    ![](./media/image95.png){width="6.5in" height="2.998611111111111in"}

3.  Send **PROMPT 4** (red, amber, and green colors). Because the card is pinned, the agent changes only that element.

    ![](./media/image96.png){width="6.5in" height="3.6638888888888888in"}

    ![](./media/image97.png){width="6.5in" height="3.5541666666666667in"}

4.  Select **View**, and set the **Region** filter to **Central**. Verify that the card turns red (**92.2%**). Then select **South** and verify that it turns amber (**99.4%**). Clear the filter.

    ![](./media/image98.png){width="6.5in" height="3.015972222222222in"}

    ![](./media/image99.png){width="6.5in" height="3.68125in"}

### Task 2: Change the design and text directly

1.  Select **Edit**. In the **Design** pane, change one setting, for example the font or the spacing, and see the result.

2.  Select the app's main heading and change it to +++Caldova Pharmacy Pulse: weekly hospital pharmacy review+++.

    ![](./media/image100.png){width="6.5in" height="3.875in"}

    **Note:** In Edit mode, you can edit static text such as headings and button labels. You can't directly edit text that comes from the semantic model.

3.  Select **Undo** in the top ribbon, and then **Redo**, to see how you can reverse any change made in chat or in Edit mode.

4.  Select **View** and check both appearance and behavior.

### Task 3: Ask the agent how the app connects to Fabric

1.  Copy **PROMPT 5** from app-prompts.txt, paste it into the chat box, and send it. This prompt doesn't change the app.

    ![](./media/image101.png){width="6.5in" height="2.964583333333333in"}

2.  Read the answer, and check that it covers:

    -   The **semantic model connector** (type **fabric-semanticmodel**) and the file where it's configured
    -   The **workspace ID** of your workspace and the **item ID** of the **CaldovaPharmacyPulse** semantic model
    -   The **executeQuery** operation, which sends DAX queries to the semantic model
    -   **Delegated** authentication: the app queries the model with the permissions of the person who uses the app

    ![](./media/image102.png){width="6.5in" height="5.479861111111111in"}

### Task 4: Inspect the Fabric app project

1.  In the app pane toolbar, select **Data**. Verify that **CaldovaPharmacyPulse** is the connected semantic model. Select it: the model opens in the Fabric portal. Note the browser address: the workspace ID follows **/groups/**, and the semantic model ID follows **/datasets/**.

    ![](./media/image103.png){width="6.5in" height="2.811111111111111in"}

2.  In Power BI Desktop for Apps, select the **VS Code** icon in the app pane toolbar. The local project opens in Visual Studio Code. If you're asked **Do you trust the authors of the files in this folder?**, select **Yes, I trust the authors**.

    ![](./media/image104.png){width="6.5in" height="2.1875in"}

    ![](./media/image105.png){width="6.5in" height="3.984027777777778in"}

3.  In the **Explorer**, expand **rayfin** and open **rayfin.yml**. Scroll to the **connectors** section, and verify that the connector **caldovapharmacypulse** has **type: fabric-semanticmodel**, and a **workspaceId** and an **itemId** in **config** that match the IDs in the browser address. The **auth** settings follow below them.

    ![](./media/image106.png){width="6.5in" height="4.045833333333333in"}

4.  Expand **rayfin \> connectors \> caldovapharmacypulse**. The **schema.ts** file contains the connector schema that Power BI Desktop for Apps generated from the semantic model metadata (tables, columns, and measures).

    ![](./media/image107.png){width="6.5in" height="4.205555555555556in"}

5.  Close Visual Studio Code without changing any file.

    **Note:** This is the same configuration that **npx rayfin connector add --type fabric-semanticmodel** writes in the Rayfin CLI path. Power BI Desktop for Apps writes it for you, and **Publish** deploys it to Fabric, like **npx rayfin up**.

### Task 5: Run a security review

An AI-generated app can work well and still expose more data than it should. Before you share the app, ask the agent to review it.

1.  Copy **PROMPT 6** from app-prompts.txt, paste it into the chat box, and send it.

    ![](./media/image108.png){width="6.5in" height="3.229861111111111in"}

2.  Read the findings. The review checks four risks:

| **Risk**               | **Why it matters**                                                                          |
|:-----------------------|:--------------------------------------------------------------------------------------------|
| Over-fetching          | Queries that return raw rows or full tables send more data to the browser than the UI needs |
| Exposed IDs or secrets | Workspace, item, or tenant IDs in client code, URLs, or logs reveal your environment        |
| Debug output           | console.log calls and verbose errors can leak data in the browser                           |
| Client-side filtering  | Data filtered in the browser has already left the semantic model                            |

![](./media/image109.png){width="6.5in" height="3.3965277777777776in"}

3.  If the agent fixed High findings, select **View** and check that the app still shows the same numbers on the **Overview** and **Sites** pages.

    ![](./media/image110.png){width="6.5in" height="4.186111111111111in"}

    **Tip:** For Caldova's app, the best pattern is to query **measures by Region, Site, Category, and Week** instead of reading the 53,498 rows of the **Sales** table.

## Exercise 6: Validate, publish, and govern

### Task 1: Check the numbers against the model

1.  In **View** mode, clear all filters on the **Overview** page.
2.  Compare the KPI cards with the values that you checked in Exercises 2 and 3:

| **Measure**         | **Expected** |
|:--------------------|:-------------|
| Total Sales         | €7,184,452   |
| Sales Target        | €7,469,160   |
| Target Attainment % | 96.2%        |
| Gross Margin %      | 41.8%        |
| Units Supplied      | 163,364      |

![](./media/image111.png){width="6.5in" height="4.472916666666666in"}

3.  If a value is different, ask the agent which measure or filter it used, for example +++Which measure and filters does the Total Sales card use?+++, and ask it to use the model's measure.

    **Important:** The same totals in the lakehouse (Exercise 2), the semantic model (Exercise 3), and the app prove that all three read the same single copy of the data in OneLake.

### Task 2: Find the stories in the data

Use the app as a regional manager would. Answer each question with the app, and then compare your answer with **expected-results.md**.

1.  **Which hospital pharmacy is furthest behind target, and why?** Open the **Sites** page and select the lowest site. In the site detail panel, look at its sales by category by month. (Expected: **Amstel Medical Centre Pharmacy**, **82.5%**. Its **Biologics** sales fall from €39,500 in July to €9,390 in August.)

> ![](./media/image112.png){width="6.5in" height="3.584722222222222in"}

![](./media/image113.png){width="6.5in" height="4.368055555555555in"}

2.  **What happened in early October?** On the **Overview** page, find the peak in the weekly line chart. (Expected: the week starting **5 October 2026**, Caldova's flu vaccination campaign. **Vaccines** sales rise from €75,147 to €138,623.)

> ![](./media/image114.png){width="6.5in" height="4.3284722222222225in"}
>
> ![](./media/image115.png){width="6.5in" height="3.9604166666666667in"}
>
> ![](./media/image116.png){width="6.5in" height="4.531944444444444in"}

3.  **Which hospital pharmacy is beating its target?** (Expected: **Hospital Central de Madrid Pharmacy**, **104.5%**, the only site above 100%.)

    ![](./media/image117.png){width="6.5in" height="3.423611111111111in"}

4.  **Why does one South site have no sales before September?** (Expected: **Santa Luzia University Hospital Pharmacy** in Lisbon opened on **1 September 2026**.)

    ![](./media/image118.png){width="6.5in" height="5.7875in"}

    ![](./media/image119.png){width="6.5in" height="3.4791666666666665in"}

    **Tip:** If the app can't answer a question easily, that's a feature request. Ask the agent to add what's missing.

### Task 3: Publish the app to the Fabric workspace

1.  In the app preview ribbon, select **Publish**.

    ![](./media/image120.png){width="6.5in" height="2.8090277777777777in"}

2.  In the **Workspaces** list, select **Caldova-PharmacyPulse-@lab.LabInstance.Id**, and select **Publish**.

    ![](./media/image121.png){width="6.5in" height="4.228472222222222in"}

3.  Wait until the **Published to Fabric** dialog appears, and select **Open app** (or select **View in Fabric** in the ribbon).

    ![](./media/image122.png){width="5.215545713035871in" height="3.416842738407699in"}

    ![](./media/image123.png){width="6.5in" height="2.765277777777778in"}

4.  Sign in if prompted, and verify that **Caldova Pharmacy Pulse** opens in the browser with the same numbers as the local preview.

### Task 4: Find the app in the workspace

1.  In the Fabric portal, open the workspace **Caldova-PharmacyPulse-@lab.LabInstance.Id**. Verify that it contains:

| **Item**                                                   | **Type**                                                      |
|:-----------------------------------------------------------|:--------------------------------------------------------------|
| CaldovaPharmacyLH                                          | Lakehouse                                                     |
| CaldovaPharmacyLH                                          | SQL analytics endpoint                                        |
| CaldovaPharmacyPulse                                       | Semantic model                                                |
| caldovapharmacypulse (your app project name, in lowercase) | App                                                           |
| caldovapharmacypulse_connector                             | User data functions (runs the app's semantic model connector) |

2.  Open the app from the workspace list.

    ![](./media/image124.png){width="6.5in" height="2.7493055555555554in"}

    **Note:** The app doesn't store a copy of the data. Each time someone opens it, its visuals query the semantic model, and the semantic model reads the Delta tables in OneLake.

### Task 5: Update the published app

1.  Back in Power BI Desktop for Apps, send **PROMPT 7** (the footer).

    ![](./media/image125.png){width="6.5in" height="3.8645833333333335in"}

    ![](./media/image126.png){width="4.471640419947507in" height="4.705558836395451in"}

2.  Check the change in **View** mode, and then select **Publish**. Because the app has one deployment, **Publish** updates the existing Fabric app directly. (**Publish as** opens the workspace picker again.)

    ![](./media/image127.png){width="6.5in" height="2.9791666666666665in"}

3.  Open the published app again and verify that the footer appears.

    ![](./media/image128.png){width="6.5in" height="2.838888888888889in"}

    **Note:** Power BI Desktop for Apps saves your local project automatically. To continue later, open Power BI Desktop for Apps and select the project under **Recently opened**.

### Task 6: Understand who can use the app

Read the following before you share an app in your organization. You don't need to share the app in this lab.

| **To...**                      | **A person needs...**                                                                                                                                                     |
|:--------------------------------|:--------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Build or edit the app          | **Build** permission on the semantic model, access to the workspace, and **Edit** permission on the app to update it                                                      |
| Open and use the published app | Permission on the **Fabric app** item, and **Read** permission on the semantic model                                                                                      |
| See data from the lakehouse    | For Direct Lake on OneLake: **Read** and **ReadAll** on the lakehouse (workspace Contributors and above already have them), or a semantic model bound to a fixed identity |

**Important:** Sharing the app doesn't grant access to the semantic model or the lakehouse. If a regional account manager can open the app but sees no data, check their permission on the **CaldovaPharmacyPulse** semantic model, and then on the **CaldovaPharmacyLH** lakehouse. Manage sensitivity labels for the app in the Fabric portal.

## Exercise 7: Clean up

1.  Close Power BI Desktop for Apps and Power BI Desktop.

2.  In the Fabric portal, open the workspace **Caldova-PharmacyPulse-@lab.LabInstance.Id**, select **Workspace settings**, and select **Remove this workspace**. Confirm. This deletes the lakehouse, the semantic model, and the app.

    ![](./media/image129.png){width="6.5in" height="2.2875in"}

    ![](./media/image130.png){width="6.5in" height="4.93125in"}

    ![](./media/image131.png){width="6.028087270341207in" height="1.7987040682414699in"}

3.  If you don't need the local project, delete the folder **C:\\LabFiles\\Lab05\\Apps\\CaldovaPharmacyPulse**.

## Troubleshooting

| **Symptom**                                          | **Cause and fix**                                                                                                                      |
|:-----------------------------------------------------|:---------------------------------------------------------------------------------------------------------------------------------------|
| Load to tables fails or the table name is rejected   | New table names must be lowercase letters, numbers, and underscores. Keep the default name                                             |
| New semantic model shows no tables                   | Refresh **Tables** in the lakehouse, wait a minute, and try again                                                                      |
| Web modeling doesn't open after you create the model | Allow pop-ups for the Fabric portal, or open the model from the workspace                                                              |
| Measures aren't saved, Update model shows (0)        | The model is open in a live connection. Use DAX query view in web modeling (Exercise 3, Task 4)                                        |
| Region totals are blank or all equal                 | A relationship is missing or uses the wrong column. Check Exercise 3, Task 2                                                           |
| Mark as date table isn't on the ribbon               | Select the **...** on the calendar table card, and select **Mark as date table**                                                       |
| Report app tile is missing                           | Turn on the Power BI Desktop for Apps preview feature, restart Power BI Desktop, and sign in                                           |
| The semantic model isn't listed in Get data          | Check that you're signed in with your lab account and that the model is in your workspace                                              |
| GitHub sign-in fails or the agent doesn't respond    | Your GitHub account needs a GitHub Copilot license. Sign out and sign in with the licensed account                                     |
| The agent built the app without data                 | The model wasn't attached. Select **+** \> **Get data** in the chat box, connect **CaldovaPharmacyPulse**, and ask the agent to use it |
| Values in the app differ from the expected values    | The agent used a filter or calculated a value itself. Ask it to use the model's measure without extra filters                          |
| Project can't be created or saved                    | The location is a OneDrive folder. Use **C:\\LabFiles\\Lab05\\Apps**                                                                   |
| A colleague opens the app but sees no data           | They need **Read** on the semantic model, and **Read** and **ReadAll** on the lakehouse for Direct Lake                                |

## Summary

In this lab, you gave Caldova's regional account managers a single app for their Monday hospital pharmacy review, and you built every layer of it in Microsoft Fabric:

-   You landed the Caldova data **once in OneLake** as Delta tables in a lakehouse, and checked it with the **SQL analytics endpoint**.
-   You created a **Direct Lake semantic model** on the lakehouse, and edited it in the Fabric portal to add relationships, a date table, and 10 measures with descriptions.
-   You used **Power BI Desktop for Apps** to connect to the semantic model and create **Caldova Pharmacy Pulse** by describing it in plain language, and refined it in chat and in Edit mode.
-   You saw how the app connects to Fabric: a **semantic model connector** of the **data app template**, with delegated authentication and DAX queries, the same configuration that the Rayfin CLI creates.
-   You ran a **security review**, checked the numbers against the model, published the app as a **Fabric app** item, updated it, and reviewed the permissions on the app, the semantic model, and the lakehouse.
