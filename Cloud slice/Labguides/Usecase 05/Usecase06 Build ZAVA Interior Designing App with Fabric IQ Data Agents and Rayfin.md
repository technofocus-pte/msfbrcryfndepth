---
title: "Usecase 6 - Build ZAVA Interior Designing App with intelligent insights using Fabric IQ, Data Agents, and Rayfin"
---

## Scenario

ZAVA Interiors is a growing interior design and home improvement company that wants to modernize how it manages customer projects, designer assignments, work orders, and collaboration across teams. The company plans to build an intelligent Interior Designing application using Microsoft Fabric, Rayfin, GitHub Copilot, and Fabric Intelligence capabilities.

As a Fabric Developer, you are tasked with rapidly building and deploying a full-stack business application using Rayfin\'s managed backend services. The application will enable interior designers and project managers to manage projects, collaborate through comments, analyze operational data, and leverage AI-powered insights using Fabric Data Agents and Fabric Intelligence.

## Introduction

Microsoft Fabric provides a unified platform for building intelligent business applications by combining data, AI, analytics, and application services. Rayfin further accelerates development by providing managed backend capabilities such as authentication, data APIs, storage, and deployment.

In this lab, you will build the **ZAVA Interior Designing App**, provision a managed backend in Microsoft Fabric, deploy the application, extend it using GitHub Copilot, and create intelligent analytics experiences using Semantic Models and Fabric Data Agents. By integrating operational data with AI-powered querying, the application enables users to gain business insights through natural language interactions without writing SQL or complex analytics code.

With **Fabric IQ**, you prepare the semantic model for AI so that the data agent understands your business rules and answers questions accurately.

This lab uses **Rayfin 2.x** (**\^2.0.0**) and the Field Services template from the Microsoft Ignite 2026 lab repository.

### Objectives

-   Create and configure a Microsoft Fabric workspace.
-   Bootstrap a new application using the Rayfin application template.
-   Explore Rayfin architecture, configuration, and data models.
-   Provision and deploy a managed backend using Microsoft Fabric.
-   Run, test, and validate the application locally and in Fabric.
-   Use GitHub Copilot CLI to generate and implement new application features.
-   Extend the application with schema-backed entities and business functionality.
-   Seed application data for analytics and reporting scenarios.
-   Build a Semantic Model using data stored in Microsoft Fabric.
-   Configure and publish a Fabric Data Agent.
-   Use natural language queries to generate intelligent business insights.
-   Prepare the semantic model for AI with **Prep data for AI** (AI data schema and AI instructions).
-   Understand how Fabric Intelligence, Data Agents, and Rayfin work together to accelerate AI-powered application development

### Create a GitHub account

**Note:** Your GitHub account needs **GitHub Copilot** access for Exercise 6. If your lab provides a GitHub account, use it and skip these steps.

-   Navigate to the GitHub with this link +++https://github.com/+++ and click on **Sign up** to proceed further.

![](./media/image1.png){width="5.833333333333333in" height="1.6362303149606299in"}

-   Now, to create a new GitHub account, enter the **email**, **password** and a unique **username** and click on **Continue** button.

![](./media/image2.png){width="5.833333333333333in" height="5.777777777777778in"}

-   Start the **verification** **puzzle** by following the instruction on the screen. Click on **Submit.**
-   Enter the **verification code** you\'ve received on your mail.

![](./media/image3.png){width="5.833333333333333in" height="4.153542213473316in"}

-   Now, with your credentials sign-in to GitHub and click on **Sign in.**

![](./media/image4.png){width="5.833333333333333in" height="6.970180446194226in"}

-   You have successfully created a new account on GitHub.

## Exercise 1: Set Up Your Environment

### Task 1: Create a Fabric workspace

In this task, you create a Fabric workspace. The workspace holds every item for this lab: the Fabric app, its SQL database, the semantic model, and the data agent.

1.  Open your browser, navigate to the address bar, and type or paste the following URL: +++https://app.fabric.microsoft.com/+++ then press the **Enter** button and sign in with your credentials

  -----------------------------------------------------------------------
  Credential   Value
  ------------ ----------------------------------------------------------
  Username     +++@lab.CloudPortalCredential(User1).Username+++

  Password     +++@lab.CloudPortalCredential(User1).Password+++
  -----------------------------------------------------------------------

-   ![](./media/image5.png){width="5.833333333333333in" height="3.2552263779527557in"}

    ![](./media/image6.png){width="5.833333333333333in" height="4.760637576552931in"}

    ![](./media/image7.png){width="5.833333333333333in" height="4.627658573928259in"}

2.  In the portal, switch to **Fabric** Mode before proceeding to create workspace.

-   ![](./media/image8.png){width="5.833333333333333in" height="4.648293963254593in"}


3.  In the Workspaces pane, click on **+New workspace** tile

-   ![](./media/image9.png){width="5.833333333333333in" height="3.816383420822397in"}

4.  In the **Create a workspace** pane that appears on the right side, enter the following details, and click on the **Apply** button.

  -----------------------------------------------------------------------
  Setting                    Value
  -------------------------- --------------------------------------------
  Name                       +++Fabric-Apps@lab.LabInstance.Id+++

  Advanced                   Under **License mode**, select **Fabric**

  Default storage format     **Small dataset storage format**
  -----------------------------------------------------------------------

-   ![](./media/image10.png){width="5.833333333333333in" height="5.733759842519685in"}

    ![](./media/image11.png){width="5.833333333333333in" height="5.736245625546807in"}

    ![](./media/image12.png){width="5.833333333333333in" height="3.2807206911636047in"}

5.  Once the workspace loads, note its exact **display name**: **Fabric-Apps@lab.LabInstance.Id**. The **npx rayfin dev** and **npx rayfin up** commands in this lab use the workspace **display name** (with **\--workspace**).

6.  Copy the URL from the browser address bar and save it in Notepad. You need it for the create command in Exercise 2 (with **\--workspace-uri**). The URL looks like https://app.fabric.microsoft.com/groups/*{workspace-id}*.

-   ![](./media/image13.png){width="5.833333333333333in" height="2.945891294838145in"}

### Task 2: Validate Required Software Setup

1.  In your Windows search box, type Visual Studio, then click on **Visual Studio Code**.

-   ![](./media/image14.png){width="5.833333333333333in" height="5.833333333333333in"}


2.  Launch Visual Studio Code and sign in using the **Sign In** button located in the upper-right corner of the application window.

-   ![](./media/image15.png){width="5.833333333333333in" height="4.007793088363955in"}

3.  Click on **Continue with GitHub**

-   ![](./media/image16.png){width="5.833333333333333in" height="6.701898512685914in"}

4.  On the GitHub sign-in page, enter the provided username or email address and password, then click **Sign in** to authenticate and connect GitHub with Visual Studio Code.

-   ![](./media/image17.png){width="5.833333333333333in" height="4.563056649168854in"}

    ![](./media/image18.png){width="5.833333333333333in" height="4.144010279965005in"}

5.  Click **Open** to open the selected repository and begin working in Visual Studio Code.

-   ![](./media/image19.png){width="5.833333333333333in" height="3.0401727909011376in"}

6.  In Visual Studio Code, click the **More Actions (⋯)** menu, select **Terminal**, and then choose **New Terminal** to open a new integrated terminal window

-   ![](./media/image20.png){width="5.833333333333333in" height="3.1719586614173227in"}

7.  In the terminal, navigate to the **Labfiles** directory

-   ![](./media/image21.png){width="5.833333333333333in" height="3.6458333333333335in"}

8.  Run the following commands in your terminal and confirm each returns a version number:

    -   `node --version`
    -   `npm --version`
    -   `git --version`
    -   `copilot --version`

9.  Confirm that Node.js reports version **24** (the minimum for the Rayfin 2.x template is **22.13**). If the version is older, ask your instructor to update the VM image; don\'t continue with an older version.

10. To make npm retry downloads if the network connection drops (ECONNRESET errors), run:

    `npm config set fetch-retries 5`

    `npm config set fetch-retry-mintimeout 20000`

    `npm config set fetch-retry-maxtimeout 120000`

11. Start the Copilot CLI once to update it: run `copilot`, run `/update`, and then run `/exit`.

-   **Note:** This lab uses Rayfin **\^2.0.0**. The create command in Exercise 2 downloads it, so you don\'t need a global Rayfin installation.

    ![](./media/image22.png){width="5.833333333333333in" height="6.192165354330709in"}

## Exercise 2: Bootstrap the App from a Template

### Task 1: Clone the lab repository

1.  Open your browser, navigate to the address bar, type or paste the following URL: +++https://github.com/technofocus-pte/ship-ai-apps-fast-with-a-managed-backend-in-microsoft-fabric1+++.

2.  (Optional) Click on **fork** to fork the repo to your account. You only need a fork if you want to keep your own copy; cloning the original repository is enough for this lab.

-   ![](./media/image23.png){width="5.833333333333333in" height="2.8982381889763777in"}

    ![](./media/image24.png){width="5.833333333333333in" height="4.240017497812773in"}

3.  In your terminal, from your working folder (e.g. C:\\Labfiles), clone the lab repository:

-   `git clone https://github.com/technofocus-pte/ship-ai-apps-fast-with-a-managed-backend-in-microsoft-fabric1.git`

    ![](./media/image25.png){width="5.833333333333333in" height="2.7126891951006122in"}

4.  Change the directory

-   `cd ship-ai-apps-fast-with-a-managed-backend-in-microsoft-fabric1`

    **Note:** The repository also contains **src/field-services-app**, a completed reference app with the comments feature already implemented. In this lab, you start from **template/field-services-app**.

    ![](./media/image26.png){width="5.833333333333333in" height="2.7626585739282588in"}

### Task 2: Bootstrap a new Rayfin project from the Field Services template

1.  Run the following command to bootstrap the project. Replace **\<workspace-uri\>** with the workspace URL that you saved in Notepad in Exercise 1. Adjust the \--template path if your clone is elsewhere:

-   `npm create -y @microsoft/rayfin@^2.0.0 -- --project-name field-services-app --template "./template/field-services-app" --workspace-uri <workspace-uri>`

    **Important:** Use **@\^2.0.0** in every **npm create** command and **\^2.0.0** for Rayfin package additions, not **latest** or prerelease tags. Keep all Rayfin packages on the same version. Inside the project, use **npx rayfin** to run the installed CLI.

    > \[!Note\] If the command fails with **npm error code ECONNRESET**, the download was interrupted. Delete the partly created folder with +++Remove-Item -Recurse -Force .\\field-services-app -ErrorAction SilentlyContinue+++ and run the create command again.

    > \[!Note\] Warnings such as **npm warn cleanup \... EPERM: operation not permitted, rmdir** come from leftover files of an earlier attempt and can be ignored if the command finishes without **npm error**. If it fails, close the other terminals, run +++Remove-Item -Recurse -Force "\$env:LOCALAPPDATA\\npm-cache\\\_npx" -ErrorAction SilentlyContinue+++, and run the create command again.

    ![](./media/image27.png){width="5.833333333333333in" height="2.93330927384077in"}

    ![](./media/image28.png){width="5.833333333333333in" height="3.353976377952756in"}

    ![](./media/image29.png){width="5.833333333333333in" height="3.3732206911636045in"}

2.  Run the Rayfin version validation using below command, and confirm that each command reports a **2.x** version:

-   `cd .\field-services-app`

    `npx rayfin --version`

    `npm list @microsoft/rayfin-cli`

    `npm list @microsoft/rayfin-core`

    `npm list @microsoft/rayfin-client`

![](./media/image30.png){width="6.5in" height="3.94375in"}

3.  Review what the create command did:

    -   Created a new **field-services-app** folder in your current directory and copied the template files into it
    -   Recorded your Fabric workspace display name for later CLI commands
    -   Ran npm install in the new project folder (this can take a couple of minutes on first run)

-   **Note:** The create command doesn\'t provision the Fabric backend. You do that with **npx rayfin dev** in Exercise 4.

### Task 3: Explore the generated project and make your first commit

In this task, you will inspect the generated project, initialize a Git repository, and make your first commit. This is important for GitHub Copilot CLI in later exercises, as it will show you clean diffs and what it will be changing when you ask it to generate code.

1.  In the **Visual Studio Code** editor, click on **File**, then navigate and click on **Open Folder**.

-   ![](./media/image31.png){width="5.833333333333333in" height="5.6050371828521435in"}

2.  Go to **C:\\Labfiles\\ship-ai-apps-fast-with-a-managed-backend-in-microsoft-fabric1**, select the **field-services-app** folder, and select **Select Folder**.

-   ![](./media/image32.png){width="6.5in" height="4.731944444444444in"}

3.  In the pop-up dialog in Visual Studio Code that appears asking if you trust the authors, select **Yes, I trust the authors**.

-   ![](./media/image33.png){width="6.5in" height="3.807638888888889in"}

    ![](./media/image34.png){width="5.833333333333333in" height="3.27291447944007in"}

4.  In Visual Studio Code, click the **More Actions (⋯)** menu, select **Terminal**, and then choose **New Terminal** to open a new integrated terminal window

-   ![](./media/image35.png){width="5.833333333333333in" height="3.554215879265092in"}

5.  In the Visual Studio Code Explorer, expand the **field-services-app** folder that was created by the bootstrap command.

-   ![](./media/image36.png){width="5.833333333333333in" height="2.98213801399825in"}

6.  Review the project structure. It should look something like this:

-   The Rayfin 2.x template uses npm workspaces:

    -   **packages/data/**: Rayfin data model (entity classes and schema)
    -   **packages/shared/**: Browser-safe record contracts shared by the frontend
    -   **packages/frontend/**: React + TypeScript frontend
    -   **rayfin/**: Rayfin backend configuration (*rayfin.yml*)
    -   **data/**: Seed data and **the original prompt + dataset used to generate this template** (worth a look if you\'re curious how it was built)
    -   **package.json**: Declares the npm workspaces and root scripts such as **build** and **dev**.

7.  In the Visual Studio Code terminal, run this command to initialize a new Git repository:

-   `git init`

    ![](./media/image37.png){width="5.833333333333333in" height="2.5026432633420823in"}

8.  Next, add all the files to the staging area with this command:

-   `git add .`

    ![](./media/image38.png){width="5.833333333333333in" height="3.5809930008748907in"}

9.  Set your Git identity. Git needs a name and an email before it can make a commit. Any values work; they only label your commits:

-   `git config --global user.name "Lab User"`

    `git config --global user.email "labuser@example.com"`

    ![](./media/image39.png){width="5.833333333333333in" height="1.4360925196850394in"}

10. Finally, make your first commit with this command:

-   `git commit -m "Initial commit - bootstrap from template"`

    ![](./media/image40.png){width="5.833333333333333in" height="2.4019597550306213in"}

    ![](./media/image41.png){width="5.833333333333333in" height="4.923931539807524in"}

## Exercise 3: Explore the App Template

In this exercise, you will quickly inspect the app you created in Exercise 2.

You will look at: - the main project folders - the Rayfin configuration file - the Rayfin data model - the frontend files you may use later

> \[!Tip\] Skim the files. You do not need to understand every line yet.

### Task 1: Explore the project structure

1.  In Visual Studio Code, expand the **field-services-app** folder.

2.  Notice these files and folders:

  -----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
  Folder / File                                          Why it matters
  ------------------------------------------------------ ----------------------------------------------------------------------------------------------------------------------------
  **rayfin/rayfin.yml**                                  Turns Rayfin managed services on or off.

  **packages/data/src/**                 Defines and registers the backend data model.

  **packages/shared/src/**               Contains browser-safe record contracts and the typed client schema.

  **packages/frontend/src/**             Contains the React + TypeScript frontend.

  **packages/frontend/src/services/**    Connects the frontend to Rayfin auth and data.

  **packages/frontend/src/pages/**       Contains the main app pages.

  **packages/frontend/vite.config.ts**   Configures Vite and the integrated local-development auth plugin.

  **data/**                                              Contains the original app spec and seed dataset.

  **package.json**                       Declares the npm workspaces and root scripts such as **dev**, **build**, and **test**. Each package owns its dependencies.

  **AGENTS.md**                                          Gives guidance for AI coding agents.
  -----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

3.  We will review the Rayfin configuration and data model in more detail in the next tasks, review the rest of the files lightly for now.

4.  Ignore the generated configuration files for now. You will come back to the important files later.

### Task 2: Explore the Rayfin YAML configuration

The **rayfin/rayfin.yml** file tells Rayfin which services this app uses.

1.  Open **rayfin/rayfin.yml**.

-   ![](./media/image42.png){width="5.833333333333333in" height="3.5121708223972004in"}

2.  Find the **services** section.

3.  Notice these services:

  ------------------------------------------------------------------------------------------------------------------------------------------------------------------------
  Service             What it does in this app
  ------------------- ----------------------------------------------------------------------------------------------------------------------------------------------------
  **auth**            Two providers are enabled: **password** (used for local development) and **fabric** (Microsoft Entra SSO, used when deployed to Microsoft Fabric).

  **data**            Creates a managed SQL database for the app.

  **storage**         Is turned off in this template, but can be enabled for blob storage.

  **staticHosting**   Hosts the built frontend from *packages/frontend/dist/* after deployment.
  ------------------------------------------------------------------------------------------------------------------------------------------------------------------------

4.  Do not edit this file yet. For now, just learn where the settings live.

### Task 3: Explore the Data Model

The **packages/data/src/** folder defines the database tables for this app.

1.  Open **packages/data/src/**.

2.  You should see these files:

    -   **schema.ts**
    -   **ServicePro.ts**
    -   **WorkOrder.ts**

-   ![](./media/image43.png){width="5.833333333333333in" height="3.985241688538933in"}

3.  Open **schema.ts** and review the imports and the **schema** array. Remember this rule: every entity must be imported and added to the **schema** array.

-   ![](./media/image44.png){width="5.833333333333333in" height="2.942250656167979in"}

4.  Open **ServicePro.ts** and review the **ServicePro** class and notice these decorators:

    -   **\@entity()** creates a database table.
    -   **\@role(\'authenticated\', \'\*\')** allows signed-in users to create, read, update, and delete rows.
    -   **\@uuid()**, **\@text(\...)**, and **\@date()** define columns.
    -   **user_id** stores the signed-in user\'s identity from auth.

-   ![](./media/image45.png){width="5.833333333333333in" height="2.6850601487314085in"}

    > \[!Note\] **user_id** is **\@text()** because auth provider user IDs are strings. It is not a relationship to another Rayfin entity.

5.  Open **WorkOrder.ts** and review the **WorkOrder** class and notice that it has similar decorators to **ServicePro**, but also has some new ones:

    -   **\@set(\...)** limits *status* to known values, such as **pending** and **completed**.
    -   **\@one(() =\> ServicePro, { optional: true })** links a work order to a service pro.
    -   **servicePro_id** stores the selected service pro ID for the app to read and write.

-   ![](./media/image46.png){width="5.833333333333333in" height="3.210417760279965in"}

6.  Remember this rule: these TypeScript entity classes are the source of truth for the database schema.

7.  Open **packages/shared/src/index.ts**. These record contracts keep frontend data access typed without importing the decorated backend classes into the browser. Keep them aligned when you change an entity.

### Task 4 (Optional): Explore the Frontend Code

You do not need to understand the full frontend in this exercise.

1.  Open **packages/frontend/src/**.

2.  If you have time, look at these files:

    -   **services/ServiceContainer.ts**: singleton that bootstraps the Rayfin client and auto-selects the right auth provider (password locally, Fabric Entra in production).
    -   **services/rayfin/RayfinFieldService.ts**: CRUD operations for *ServicePro* and *WorkOrder* using the typed Rayfin data API.

3.  Keep these ideas in mind:

    -   The frontend uses types generated from the Rayfin schema.
    -   If you change a field in **packages/data/src/**, TypeScript can help find frontend code that needs updating.
    -   The app does not use a hand-written REST client.

## Exercise 4: Run the App Locally

In this exercise, you will run the Field Services app locally.

You will **provision a Fabric backend** and start the **frontend dev server** locally with one command: **npx rayfin dev**. Then you will sign in, create a Service Pro profile, complete a work order, and test the manager view.

> \[!Note\] In this lab, you use the same signed-in account to switch between the Service Pro and manager views. Switching views isn\'t an authorization boundary. In a production app, roles would be assigned to authenticated identities and enforced server-side.

### Task 1: Start the development session

The **rayfin dev** command provisions a missing managed backend (database, auth, data API) in your Fabric workspace, applies your schema, and starts the frontend locally. It doesn\'t publish the static frontend; you do that in Exercise 5.

1.  Use the Visual Studio Code terminal from the previous exercise. It should already be in the **field-services-app** folder.

2.  The lab VM has no OS keychain, so allow Rayfin to store its sign-in token in a local file, and then start the development session:

-   `$env:RAYFIN_ENCRYPTION_FALLBACK_ENABLED = "true"`

    `npx rayfin dev --workspace "Fabric-Apps@lab.LabInstance.Id"`

    ![](./media/image47.png){width="5.833333333333333in" height="1.0419378827646544in"}

    > \[!Important\] The **\$env:** setting applies only to the current terminal. If Rayfin reports **OS keychain is not available and plaintext token storage is not enabled**, run +++\$env:RAYFIN_ENCRYPTION_FALLBACK_ENABLED = "true"+++ in that terminal, and then run the command again. You can also add **\--encryption-fallback-enabled** to the **npx rayfin dev** or **npx rayfin up** command.

3.  On the first run, the CLI:

    -   Opens a browser to sign you in to Microsoft Entra (automatic if you already have an SSO session from Exercise 1).
    -   Creates a **Fabric App** item in your workspace and provisions a managed **SQL database**.
    -   Applies your schema and generates a publishable key.
    -   Writes the connection details into **packages/frontend/.env.local**.
    -   Starts the local frontend with the template\'s Vite development server.

-   ![](./media/image48.png){width="6.5in" height="2.8472222222222223in"}

4.  Watch the terminal for progress. The first run takes a couple of minutes. Wait for the local frontend URL to appear and leave the command running.

-   \[!Tip\] The CLI saves the deployment details to **rayfin/.deployments.json**, so later **rayfin dev** and **rayfin up** runs reuse the same backend. Keep generated environment files private and don\'t commit credentials or keys.

    > \[!Note\] **npx rayfin** uses the project\'s installed CLI. Check that **npx rayfin \--version** reports a **2.x** version.

### Task 2: Open the local frontend

**rayfin dev** has already started the frontend; you don\'t need to run **npm run dev** separately.

1.  Copy the local frontend URL shown in the terminal, which should be similar to http://localhost:5173, and open it in a new browser tab.

-   ![](./media/image49.png){width="6.5in" height="2.970833333333333in"}

2.  The Vite local-development plugin uses the Rayfin CLI\'s Microsoft sign-in to establish the app session automatically, so you don\'t need a separate email and password. If you\'re prompted, sign in with the same Microsoft account that you used for Fabric.

3.  Confirm that the app opens.

-   \[!Tip\] If automatic sign-in fails, check that **rayfin/rayfin.yml** contains **externalEntraExchange: true** under **services \> auth \> fabric**, and then restart **rayfin dev**.

### Task 3: Sign up as a Service Pro

The authentication page includes a **\"Sign in with Microsoft\"** button, and the backend uses Microsoft Entra (Fabric SSO) for sign-in.

1.  Confirm that you\'re signed in with your lab account. If the sign-in page is shown instead, select the **Sign in with Microsoft** button and sign in with the same Microsoft account you used for Fabric:

    -   **Username**: +++@lab.CloudPortalCredential(User1).Username+++
    -   **TAP**: +++@lab.CloudPortalCredential(User1).AccessToken+++

-   ![](./media/image50.png){width="5.833333333333333in" height="3.410599300087489in"}

2.  After successful sign-in, a Microsoft Fabric dialog will pop up asking you to allow the app to use your Microsoft Fabric credentials. Select **Accept** to continue.

3.  After successful authentication, you should land in the Service Pro First Access view where you can create your profile.

-   ![](./media/image51.png){width="5.833333333333333in" height="2.635773184601925in"}

4.  Create your Service Pro profile by entering your name and relevant skills.

5.  For the skills, enter a few relevant skills such as:

-   `painting, hanging, drilling`

6.  Complete the profile creation by selecting **Create Profile**.

-   ![](./media/image52.png){width="5.833333333333333in" height="2.6566896325459317in"}

    ![](./media/image53.png){width="6.5in" height="3.1013888888888888in"}

7.  After your profile is created, you should see the **Jobs** view with the seeded work order for you to test with.

-   ![](./media/image54.png){width="6.5in" height="3.1013888888888888in"}

8.  Accept the work order by selecting the **Accept job** button on the work order card.

-   ![](./media/image55.png){width="5.833333333333333in" height="2.975470253718285in"}

    ![](./media/image56.png){width="5.833333333333333in" height="2.8778805774278213in"}

9.  Mark the work order complete by selecting the **Mark done** button on the work order card.

-   ![](./media/image57.png){width="5.833333333333333in" height="2.9147331583552054in"}

    ![](./media/image58.png){width="5.833333333333333in" height="2.3427351268591425in"}

### Task 4: Explore the manager view

The same app also includes a manager view.

1.  Select **Manager** in the app navigation bar. You can also open the manager URL directly:

-   +++http://localhost:5173/manager/+++

    ![](./media/image59.png){width="5.833333333333333in" height="3.1306299212598425in"}

2.  Review the manager view and create a new work order by completing the form and selecting **Create order**.

-   Name: `Adam`

    Address: `1234 Example Street 3 Suite 100 Springfield,IL 627045 United States`

    Task: `Hang large painting in living room`

    ![](./media/image60.png){width="6.5in" height="2.970833333333333in"}

    ![](./media/image61.png){width="5.833333333333333in" height="2.944219160104987in"}

3.  Assign the work order to your Service Pro profile.

-   ![](./media/image62.png){width="5.833333333333333in" height="2.6175699912510937in"}

4.  Select **Jobs** in the top navigation bar.

-   ![](./media/image63.png){width="5.833333333333333in" height="2.6175699912510937in"}

5.  Confirm that the assigned work order appears for the Service Pro.

6.  Back in the Visual Studio Code terminal, stop the development session (**rayfin dev**) by pressing **Ctrl+C**.

-   ![](./media/image64.png){width="5.833333333333333in" height="3.0103816710411198in"}

## Exercise 5: Verify the Production Deployment on Microsoft Fabric

In Exercise 4, you ran **npx rayfin dev** to provision the Rayfin backend in Microsoft Fabric and run the frontend locally. That command didn\'t publish the frontend.

In this exercise, you run **npx rayfin up** to build the frontend (**npm run build:fabric**), publish it to Microsoft Fabric\'s managed static hosting, and apply any pending backend changes. Each **rayfin up** updates the deployment associated with your Microsoft Fabric workspace.

You will: - Open the hosted app URL generated by **rayfin up** - Sign in with Microsoft Fabric - Confirm that the hosted app uses the same backend, database, and schema as the app you tested locally - Optionally inspect the deployed app and SQL Database items in the Microsoft Fabric portal

### Task 1: Open the live app

1.  In the **field-services-app** terminal, deploy the app:

-   `npx rayfin up --workspace "Fabric-Apps@lab.LabInstance.Id"`

2.  Wait for the CLI to build and publish the frontend. In the command output, find the **static hosting URL** printed by the CLI.

-   ![](./media/image65.png){width="5.833333333333333in" height="1.4675437445319335in"}

    ![](./media/image66.png){width="5.833333333333333in" height="1.8217847769028872in"}


    > \[!Tip\] If you missed the hosting URL, run **npx rayfin up** status from the **field-services-app** folder to print the current deployment details.

3.  Open the hosting URL in a new browser tab. The app displays the same auth page as your local frontend, including the **Sign in with Microsoft** button, because both use the same Fabric backend.

4.  Select **Sign in with Microsoft** just like you did in Exercise 4.

-   ![](./media/image67.png){width="6.5in" height="3.1013888888888888in"}

5.  After authentication completes, confirm that you land in the Service Pro view.

-   ![](./media/image68.png){width="5.833333333333333in" height="2.9718416447944005in"}

6.  Confirm that you can see the same profile and work orders you created in the previous exercise. This verifies that the hosted app is using the same database as the app you tested locally.

7.  Select **Manager** in the app navigation bar (or append /manager/ to the hosting URL) and create a couple of new work orders.

-   ![](./media/image69.png){width="6.5in" height="3.2291666666666665in"}

    At this point, you have verified that the app is live. Any user with access to your Microsoft Fabric workspace can open the hosted app and use the deployed backend.

    > \[!Tip\] **Need separate dev and production environments?** Run npx rayfin up against a second Microsoft Fabric workspace to create a separate deployment with its own backend, database, and frontend. Then switch between deployments anytime with npx rayfin up switch. Each deployment is tracked independently in **rayfin/.deployments.json**.

### Task 2: Inspect the deployment in Fabric

Let\'s take a look at the deployed app and database in the Microsoft Fabric portal.

1.  Open the Microsoft Fabric portal at +++https://app.fabric.microsoft.com+++.

2.  Open the **Fabric-Apps@lab.LabInstance.Id** workspace you created in Exercise 1.

-   ![](./media/image70.png){width="6.5in" height="3.671527777777778in"}

3.  Confirm that the workspace contains a **Fabric data app** item and a **SQL Database** item. The **ServicePro** and **WorkOrder** tables are stored in the SQL Database item.

-   ![](./media/image71.png){width="6.5in" height="3.671527777777778in"}

4.  Select the Fabric SQL Database item to open it, and in the left explorer, expand the **field-services-app** database and then expand **dbo \> Tables** to see the **ServicePro** and **WorkOrder** tables.

5.  Select each table to see the data contained within it.

-   ![](./media/image72.png){width="6.5in" height="5.116666666666666in"}

    ![](./media/image73.png){width="6.5in" height="1.9333333333333333in"}

    ![](./media/image74.png){width="5.833333333333333in" height="2.6076432633420823in"}

## Exercise 6: Add a Feature with Copilot CLI

In the previous exercises, you deployed the Field Services app to Microsoft Fabric and confirmed that the hosted app uses the same Rayfin backend as your local development experience. In this exercise, you will use GitHub Copilot CLI to implement a schema-backed comments feature for work orders.

The comments feature gives each work order a conversation thread where service pros and managers can discuss job details over time. Implementing this feature requires changes across the Rayfin data model, permissions, typed data access, and React user interface.

By completing this exercise, you will: - Review the project-specific agent instructions that guide GitHub Copilot CLI. - Launch GitHub Copilot CLI from the Field Services app project. - Generate a Rayfin-backed **Comment** entity and comments user interface. - Review the generated schema, permission, data access, and frontend changes. - Apply the schema update to the Microsoft Fabric backend. - Redeploy the app and validate the comments workflow locally and in the hosted app.

### Task 1: Review the project agent instructions

The app template includes agent instructions that help GitHub Copilot CLI generate Rayfin code that follows the project\'s conventions.

The Rayfin agent skill provides domain guidance for entities, decorators, permissions, schema updates, and typed client usage. The project-level **AGENTS.md** file adds repository-specific context, including architecture notes, important files, and implementation conventions.

1.  In Visual Studio Code, Open **AGENTS.md** at the project root.

-   ![](./media/image75.png){width="5.833333333333333in" height="3.3863484251968505in"}

2.  Review the guidance so you understand the context GitHub Copilot CLI will use while editing this project.

3.  Open **package.json** and confirm that **\@microsoft/rayfin-mcp** is listed in the development dependencies.

-   ![](./media/image76.png){width="5.833333333333333in" height="3.780439632545932in"}

    > \[!Tip\] The template installs the Rayfin agent skill automatically. If you start from a blank project in the future, install the agent files by running npx rayfin init ai-files install from the project folder.

### Task 2: Launch GitHub Copilot CLI

Start GitHub Copilot CLI from the app project folder so it can read the project files, agent instructions, and Rayfin configuration.

1.  Open a terminal in Visual Studio Code.

-   ![](./media/image77.png){width="5.833333333333333in" height="3.461537620297463in"}

2.  Launch GitHub Copilot CLI:

-   `copilot`

    ![](./media/image78.png){width="5.833333333333333in" height="1.9133945756780402in"}

    ![](./media/image79.png){width="5.833333333333333in" height="3.7598326771653543in"}

    > \[!Tip\] When GitHub Copilot CLI asks to edit files or run commands, review each proposed action before you approve it. Avoid the **\--yolo** option, which approves every action automatically.

3.  In the GitHub Copilot CLI prompt, type the following command and press Enter to sign in:

-   `/login`

    ![](./media/image80.png){width="5.833333333333333in" height="3.229902668416448in"}

    ![](./media/image81.png){width="5.833333333333333in" height="3.3129943132108486in"}

    ![](./media/image82.png){width="5.833333333333333in" height="3.4701060804899386in"}

    ![](./media/image83.png){width="5.833333333333333in" height="4.075691163604549in"}

    ![](./media/image84.png){width="5.833333333333333in" height="4.179917979002624in"}

    ![](./media/image85.png){width="5.833333333333333in" height="5.615941601049869in"}

    ![](./media/image86.png){width="5.833333333333333in" height="3.319846894138233in"}

4.  In the GitHub Copilot CLI prompt, open the model picker by typing the following command and enter:

-   `/model`

    ![](./media/image87.png){width="5.833333333333333in" height="4.420995188101488in"}

5.  Select a model that\'s available for your account (for example, **GPT-5.4**) by using the arrow keys and Enter, and choose **low** reasoning effort.

-   ![](./media/image88.png){width="5.833333333333333in" height="3.334458661417323in"}

    ![](./media/image89.png){width="5.833333333333333in" height="3.639828302712161in"}

    > \[!Tip\] The model selection applies to the current GitHub Copilot CLI session. If you exit and start GitHub Copilot CLI again, repeat this step.

### Task 3: Generate the comments feature

Use GitHub Copilot CLI to generate the comments feature without applying the backend schema change yet.

1.  In the GitHub Copilot CLI prompt, paste the following implementation request. It\'s written for Rayfin 2.x:

-   Implement a comments feature for work orders. Comments should provide a history of interventions so service pros and the manager can communicate about a work order. Each comment must include an id, userId, createdAt, workOrderId, and content. Keep the comments section collapsed by default. Let the attendee add comments from the assigned service-pro experience and reply from the manager experience using the same signed-in account. These are switchable demonstration views, not independently authorized roles. Preserve authenticated backend access; do not treat the view switch as authorization or add a second account requirement. Generate the code, but do not apply the backend schema change yet.

        Use ^2.0.0 for Rayfin package additions and @^2.0.0 in every npm create command, rather than latest or prerelease tags. Use the project's installed CLI and keep participating Rayfin packages version-matched.

        Preserve the existing RayfinClient.create composition with browserSession and dataService. Select every field the comments UI needs, convert wire dates at the service boundary, and do not treat partial mutation responses as complete records.

    ![](./media/image90.png){width="5.833333333333333in" height="4.292451881014873in"}

    ![](./media/image91.png){width="5.833333333333333in" height="4.0271008311461065in"}

    ![](./media/image92.png){width="5.833333333333333in" height="4.238029308836396in"}

2.  Review the plan and allow GitHub Copilot CLI to apply the code changes. Confirm that it creates:

    -   A new **WorkOrderComment** entity under **packages/data/src/**
    -   An update to **packages/data/src/schema.ts** that registers the new entity
    -   A matching record contract in **packages/shared/src/index.ts**
    -   A collapsed-by-default **Comments** section in the work-order UI, with typed Rayfin client calls

-   \[!Note\] Your entity could be named **Comment** or **WorkOrderComment**. The important part is that it includes the required fields and is registered in the schema. This lab calls it **WorkOrderComment**.

![](./media/image93.png){width="6.5in" height="3.136111111111111in"}

3.  If Copilot only shows the code instead of creating the files, create the backend files manually. Skip these steps if **packages/data/src/WorkOrderComment.ts** already exists.

4.  In the Explorer, right-click **packages/data/src/**, select **New File**, and name it +++WorkOrderComment.ts+++. Copy this into it:

-   import { date, entity, role, text, uuid } from '@microsoft/rayfin-core';
        import type { WorkOrderComment as WorkOrderCommentRecord } from '@field-services/shared';

        @entity()
        @role('authenticated', ['create', 'read', 'delete'])
        export class WorkOrderComment implements WorkOrderCommentRecord {
          @uuid() id!: string;
          @text({ min: 1, max: 200 }) userId!: string;
          @date() createdAt!: Date;
          @uuid() workOrderId!: string;
          @text({ min: 1, max: 2000 }) content!: string;
        }

5.  Make sure **packages/data/src/schema.ts** has:

-   import { ServicePro } from './ServicePro.js';
        import { WorkOrder } from './WorkOrder.js';
        import { WorkOrderComment } from './WorkOrderComment.js';

        export type { FieldServiceSchema } from '@field-services/shared';

        export const schema = [ServicePro, WorkOrder, WorkOrderComment];

6.  Make sure **packages/shared/src/index.ts** contains the **WorkOrderComment** contract and that **FieldServiceSchema** includes it:

-   export interface WorkOrderComment {
          id: string;
          userId: string;
          createdAt: Date;
          workOrderId: string;
          content: string;
        }

        // inside the existing FieldServiceSchema type, add:
        //   WorkOrderComment: WorkOrderComment;

7.  Make sure **packages/data/src/index.ts** exports the new entity:

-   export { ServicePro } from './ServicePro.js';
        export { WorkOrder } from './WorkOrder.js';
        export { WorkOrderComment } from './WorkOrderComment.js';
        export { schema } from './schema.js';
        export type { FieldServiceSchema, WorkOrderStatus } from '@field-services/shared';


-   \[!Note\] If you create these files manually, ask GitHub Copilot CLI to add the comments UI that uses them: +++Add a collapsed-by-default Comments section to work-order details that lists and creates WorkOrderComment records with the typed Rayfin client, in both the Service Pro and manager views.+++

### Task 4: Review the generated implementation

Before applying backend changes, review the files generated by GitHub Copilot CLI.

1.  Open the Visual Studio Code Source Control view.

-   ![](./media/image95.png){width="5.833333333333333in" height="2.5592213473315835in"}


2.  Review each changed file.

3.  Confirm that the implementation includes a comment entity, schema registration, permission logic, data access updates, and user interface updates.

4.  If you prefer the terminal, run **git status** or **git diff** from the **field-services-app** folder to inspect the same changes.

-   Expected changes include:

    -   A new file under `packages/data/src/`, such as `WorkOrderComment.ts`
    -   An update to `packages/data/src/schema.ts`
    -   An update to `packages/shared/src/index.ts`
    -   New or updated files under `packages/frontend/src/components/`, `pages/`, `hooks/`, or `services/`
    -   A comments user interface that is collapsed by default

    ![](./media/image96.png){width="5.833333333333333in" height="4.974066054243219in"}

    ![](./media/image97.png){width="5.833333333333333in" height="2.6515146544181976in"}

    ![](./media/image98.png){width="5.833333333333333in" height="2.7793383639545057in"}

    The implementation should rely on Rayfin decorators, schema generation, permission policies, and the typed client. You should not need to create a hand-written REST endpoint, migration script, or authorization middleware for this feature.

### Task 5: Apply the schema update and redeploy

The implementation request asked GitHub Copilot CLI to generate code without applying backend changes. To test the feature, apply the new schema to the Microsoft Fabric backend and redeploy the app.

1.  Exit GitHub Copilot CLI by typing +++/exit+++ in the prompt.

-   ![](./media/image99.png){width="5.833333333333333in" height="3.6907950568678913in"}

2.  In a terminal in the **field-services-app** folder, apply the database schema update:

-   `npx rayfin up db apply`

    ![](./media/image100.png){width="5.833333333333333in" height="4.022221128608924in"}

3.  Confirm that the command completes successfully and creates the new **Comments** table.

-   ![](./media/image101.png){width="6.5in" height="4.513888888888889in"}

    > \[!Note\] If the command warns about destructive changes, stop and review the listed operations before continuing. Adding a new entity should not require dropping or renaming existing columns.

4.  The manual fix in **RayfinFieldService.ts** (the **updateWorkOrderNote** statement) from the earlier version of this lab isn\'t needed with the Rayfin 2.x template. If TypeScript reports an error during the next step, give the error to GitHub Copilot CLI and ask for a targeted fix (see Task 7).

5.  Deploy the updated backend API metadata and frontend:

-   `npx rayfin up --workspace "Fabric-Apps@lab.LabInstance.Id"`

    ![](./media/image102.png){width="5.833333333333333in" height="2.2048151793525808in"}

    ![](./media/image103.png){width="5.833333333333333in" height="4.4033300524934385in"}

    ![](./media/image104.png){width="5.833333333333333in" height="4.4033300524934385in"}

    > \[!Note\] The full rayfin up flow can also apply pending database migrations. In this lab, you applied the database change first so the schema update is visible as a separate step.

### Task 6: Validate the comments workflow

Test the comments feature from both the local development app and the hosted app.

1.  Start the local development session if it\'s not already running:

-   `npx rayfin dev --workspace "Fabric-Apps@lab.LabInstance.Id"`

    ![](./media/image105.png){width="5.833333333333333in" height="3.7260892388451445in"}

2.  Open the local app at the Vite dev server URL, such as <http://localhost:5173>.

-   ![](./media/image106.png){width="5.833333333333333in" height="3.5856266404199477in"}

    ![](./media/image107.png){width="5.833333333333333in" height="3.0167104111986003in"}

3.  Open a work order assigned to your Service Pro profile.

-   ![](./media/image108.png){width="5.833333333333333in" height="3.0028444881889764in"}

4.  Expand the new **Comments** section.

-   ![](./media/image109.png){width="5.833333333333333in" height="2.9813123359580054in"}

5.  Add a comment to the work order.

-   ![](./media/image110.png){width="6.5in" height="3.4305555555555554in"}

    ![](./media/image111.png){width="6.5in" height="2.717361111111111in"}

6.  Select **Manager** in the app navigation bar.

-   ![](./media/image112.png){width="5.833333333333333in" height="3.028626421697288in"}

7.  Open the same work order and confirm that the manager can see the comment thread.

-   ![](./media/image113.png){width="5.833333333333333in" height="3.1667760279965003in"}

8.  Add a reply from the manager view.

9.  Select **Jobs** and confirm that the reply appears in the same thread. Reload the page and expand the **Comments** section again to confirm that the comments persist.

-   ![](./media/image114.png){width="5.833333333333333in" height="3.027813867016623in"}

    ![](./media/image115.png){width="5.833333333333333in" height="3.107222222222222in"}

10. Open the live hosting URL from Exercise 5 and repeat a quick smoke test to confirm that the deployed app also includes the comments feature.

-   ![](./media/image116.png){width="5.833333333333333in" height="3.0374081364829397in"}

    ![](./media/image117.png){width="5.833333333333333in" height="3.107334864391951in"}

### Task 7: Refine the implementation if needed

If the feature doesn\'t work as expected, use GitHub Copilot CLI to make a targeted fix. Include the observed behavior, error message, or screenshot details in your prompt.

1.  Start **copilot** in the **field-services-app** folder, and use a follow-up prompt such as:

-   +++The Comments section is not collapsed by default. Please fix it.+++

    +++This error appears when I post a comment: \<paste the error message\>. Please fix it.+++

    +++The manager view cannot see comments on assigned work orders. Please review the data access and fix the issue.+++

2.  Review the proposed changes, and then repeat the relevant steps from Task 5 and Task 6.

## Exercise 7: Seed Data for Analysis

In Exercise 6, you implemented and deployed a schema-backed comments feature. In this exercise, you will seed the backend with a richer dataset for the analysis-focused steps that follow.

Seeding data provides a realistic set of service pros, work orders, and statuses so the next analysis-focused exercises have meaningful data to query.

By completing this exercise, you will: - Use the built-in admin experience to seed the database. - Confirm that the app now includes a larger, more realistic dataset. - Optionally add additional comments to improve downstream analysis scenarios.

### Task 1: Open the admin page and seed the database

The template includes an authenticated admin page at \*\*/\_admin/\*\* that can restore a fixed sample dataset from **packages/frontend/src/data/field-service-seed.json**.

1.  In the hosted app, navigate directly to admin by appending +++/\_admin/+++ to the hosting URL.

-   ![](./media/image118.png){width="5.833333333333333in" height="2.800152012248469in"}

2.  Confirm that the admin page is accessible while you are signed in.

3.  Check the workspace and app item IDs shown on the page, and confirm that they identify your app.

4.  Select **Restore sample data**. This adds missing records from a fixed dataset of **12** synthetic Service Pros and **1,040** work orders spanning April 30, 2025 through April 30, 2026.

-   ![](./media/image119.png){width="5.833333333333333in" height="2.7204604111986in"}

5.  Wait for the operation to complete.

-   \[!Important\] Timeouts and throttling retry automatically, and the page shows when it\'s waiting. To interrupt safely, select **Pause after current batch**. After a pause, reload, or error, return in the same browser and account and select **Resume restore**. Stable record IDs prevent duplicates.

> \[!Alert\] Don\'t select **Reset app data**. Reset permanently removes every profile, work order, and comment in the app, including your exercise work.

1.  Confirm that the completion message reports the current totals. Your own profile, work orders, and comments are preserved, so totals can be higher than the sample counts.

-   ![](./media/image120.png){width="5.833333333333333in" height="2.833655949256343in"}

### Task 2: Validate the seeded dataset in the app

After the seed operation completes, confirm that the larger dataset is visible in the main app experiences.

1.  Return to the Service Pro view.

2.  Confirm that you now see a broader set of work orders across multiple statuses.

3.  Select **Manager** in the app navigation bar to review all sample service pros and work orders.

-   \[!Note\] The **Jobs** view shows only your own assignments and unassigned jobs. The synthetic Service Pros aren\'t additional sign-in accounts.

    ![](./media/image121.png){width="5.833333333333333in" height="2.6515146544181976in"}

4.  Confirm that the sample records include **92** pending/unassigned, **15** assigned, **8** in progress, **755** completed, **112** needing follow-up, and **58** cancelled work orders. Your own exercise records add to these totals.

-   ![](./media/image122.png){width="5.833333333333333in" height="3.07794728783902in"}

5.  Open a few records and verify that seeded data includes varied skills, locations, and operational states.

## Exercise 8: Explore Data with Fabric Intelligence

In Exercise 7, you seeded the database with a realistic production dataset. In this exercise, you will use Microsoft Fabric intelligence capabilities to query that data using natural language.

The Microsoft Fabric SQL Database provisioned by Rayfin is a first-class citizen in your Fabric workspace. You will build a Power BI semantic model over it, publish it to Fabric, and create a **Fabric data agent** that lets you ask questions like \"Which Service Pro has the most completed jobs?\" without writing a single line of SQL.

By completing this exercise, you will: - Build and publish a semantic model over the service pro, work order, and comments tables. - Create a Fabric data agent backed by the semantic model. - Query the agent with natural-language questions about your production data. - Optionally call the agent from a Fabric notebook using the Fabric Data Agent SDK.

### Task 1: Build a Semantic model

A semantic model gives the data agent a clean, well-described view of your data --- including table relationships, friendly column names, and descriptions so it can translate natural-language questions into accurate queries.

1.  Navigate to the Microsoft Fabric portal and open the workspace you created for this lab.

-   ![](./media/image123.png){width="5.833333333333333in" height="2.5135804899387577in"}

2.  Select **+ New item** from the top menu and in the dialog, search and select **Semantic model**.

-   ![](./media/image124.png){width="5.833333333333333in" height="1.9378969816272966in"}

3.  In the semantic model creation experience, select **OneLake catalog** as the data source type.

-   ![](./media/image125.png){width="5.833333333333333in" height="2.7320669291338584in"}

4.  Select the **SQL Database** item and select **Connect**.

-   ![](./media/image126.png){width="5.833333333333333in" height="2.8261548556430447in"}

5.  Provide a name for the semantic model, in this case, +++FieldServices+++.

6.  Select the **ServicePros**, **WorkOrders**, and **Comments** tables to include in the model and select **Confirm** to create the model.

-   \[!Note\] The comments table is named after the entity that GitHub Copilot CLI created in Exercise 6: **Comments** (entity **Comment**) or **WorkOrderComments** (entity **WorkOrderComment**). This lab uses **Comments**. If your table has the other name, use it wherever this exercise says **Comments**.

-   \[!Tip\] If you don\'t see the **Comments** table when creating a semantic model please wait a few minutes, refresh your page and create the semantic model again.

    ![](./media/image127.png){width="3.9377023184601927in" height="4.923863735783027in"}

    ![](./media/image128.png){width="6.5in" height="3.290277777777778in"}

    > > \[!Note\] This process will take a few minutes to complete.

7.  Define the relationship between the **ServicePros** and **WorkOrders** tables by dragging the **servicePro_id** column from **WorkOrders** onto the **id** column in **ServicePros**.

-   ![](./media/image129.png){width="6.5in" height="3.604861111111111in"}

8.  In the **New relationship** dialog, set **Cardinality** to **Many to one (\*:1)** and **Cross-filter direction** to **Single**. Confirm that **ServicePros** is on the **one** side and **Make this relationship active** is selected. Leave **Assume referential integrity** cleared, because work orders can be unassigned. Select **Save**.

-   ![](./media/image130.png){width="5.833333333333333in" height="5.910179352580927in"}

    ![](./media/image131.png){width="6.5in" height="3.2729166666666667in"}

9.  Define the relationship between the **Comments** and **WorkOrders** tables by dragging the **workOrderId** column from **Comments** onto the **id** column in **WorkOrders**.

-   ![](./media/image132.png){width="6.5in" height="3.234027777777778in"}

10. Set **Cardinality** to **Many to one (\*:1)** and **Cross-filter direction** to **Single**, with **WorkOrders** on the **one** side. Keep the relationship active and select **Save**.

-   \[!Important\] Check the relationship settings explicitly. Direct Lake can infer the wrong cardinality from the current row counts.

    ![](./media/image133.png){width="4.652393919510061in" height="4.725705380577428in"}

    ![](./media/image134.png){width="6.5in" height="3.634027777777778in"}

11. Rename key columns to clear, readable labels. For each of the three tables rename the following columns:

12. To rename a column, select it in the **Data** view, then expand each table to view its columns. Right-click the column and select **Rename**.

    1.  ServicePros:

    -   **id** → `ServiceProId`

-   ![](./media/image135.png){width="5.9528860454943135in" height="3.4453105861767277in"}

    ![](./media/image136.png){width="5.752272528433946in" height="3.5569608486439197in"}

    2.  WorkOrders:

    -   **id** → `WorkOrderId`

    ![](./media/image137.png){width="6.112626859142607in" height="3.2646981627296587in"}

    ![](./media/image138.png){width="4.5832863079615045in" height="2.4903707349081365in"}

    -   **scheduledAt** → `ScheduledDate`

    ![](./media/image139.png){width="5.833333333333333in" height="2.924040901137358in"}

    ![](./media/image140.png){width="6.5in" height="3.5034722222222223in"}

13. Select each table and add descriptions to the tables from the **Properties** pane. The descriptions are as follows:

    -   **ServicePros:** `Service professionals who perform jobs at customer locations. Each has a set of skills and may be assigned to work orders.`

-   ![](./media/image141.png){width="6.5in" height="2.90625in"}

    -   **WorkOrders:** `Work orders for field service jobs. Each has a status, may be assigned to a Service Pro, and has a scheduled date.`

    ![](./media/image142.png){width="6.5in" height="3.1152777777777776in"}

    -   **Comments:** `Comments on work orders. Each comment is associated with a single work order and includes content, the authoring user, and a timestamp.`

    ![](./media/image143.png){width="6.5in" height="3.0388888888888888in"}

    > \[!Tip\] Adding descriptions is optional but highly recommended, as the data agent uses them to understand your data and answer questions accurately. Spend a few minutes here, it pays back tenfold in agent answer quality.

14. Confirm that the model can query the seeded data. Select **DAX query view** at the bottom, and run +++EVALUATE ROW ( "WorkOrders", COUNTROWS ( WorkOrders ), "ServicePros", COUNTROWS ( ServicePros ) )+++. The result should show more than 1,040 work orders and 12 or more Service Pros.

-   \[!Tip\] The first query after the model is created or refreshed loads the tables into memory and can take up to a minute or fail with **Something went wrong**. Select **Run** again. If it still fails, go to the workspace, select **\...** next to the semantic model, select **Refresh now**, and check **Refresh history**.

    > \[!Note\] If the model shows only your own few work orders, the sample data from Exercise 7 isn\'t in this backend yet. Run **Restore sample data** on the hosted app\'s **/\_admin/** page, and then refresh the semantic model.


### Task 2: Prepare the semantic model with Prep data for AI

When a data agent queries a **semantic model**, the DAX generation tool uses the model\'s metadata and its **Prep data for AI** configuration. **Instructions that you add at the data agent level aren\'t passed to the DAX generation tool.** Prep data for AI has three parts: an **AI data schema** (which tables, columns, and measures the AI uses), **AI instructions** (business terms and rules), and **verified answers**. Power BI Copilot uses the same configuration.

1.  **** With the **FieldServices** semantic model open, select **Prep data for AI** on the ribbon.

-   ![](./media/image145.png){width="6.5in" height="2.321527777777778in"}

    > \[!Note\] If **Prep data for AI** isn\'t available, ask your instructor to confirm that the Copilot tenant settings are enabled in Fabric.

2.  Select the **Simplify data schema** tab. Keep the **ServicePros**, **WorkOrders**, and **Comments** tables selected, and clear technical columns that users never ask about (for example, **user_id** and **userId**). Select **Apply**.

![](./media/image146.png){width="6.5in" height="2.6590277777777778in"}

![](./media/image147.png){width="6.5in" height="2.966666666666667in"}

3.  Select the **Add AI instructions** tab, and paste the following instructions:

-   ZAVA field-services model.
        - WorkOrders.status is one of: pending, assigned, in_progress, completed, needs_followup, cancelled.
          "Open" work orders are pending, assigned, in_progress, or needs_followup.
        - Use WorkOrders[ScheduledDate] for all time-based questions about when jobs happen.
          The sample data covers April 30, 2025 to April 30, 2026.
        - A work order belongs to a Service Pro through WorkOrders[servicePro_id] = ServicePros[ServiceProId].
          Work orders without a Service Pro are unassigned.
        - ServicePros[skills] is a comma-separated text list. Use CONTAINSSTRING to find a skill.
        - Comments belong to a work order through Comments[workOrderId] = WorkOrders[WorkOrderId].
        - Show names, not IDs.

    ![](./media/image148.png){width="6.5in" height="2.6972222222222224in"}

    ![](./media/image149.png){width="6.5in" height="2.9694444444444446in"}

    > \[!Note\] Adjust the column names to match your model (for example, the exact name of the skills column).

4.  Select **Apply**, and close the **Prep data for AI** pane.

### Task 3: Create a Fabric data agent

1.  From the left navigation bar, select **Fabric-Apps@lab.LabInstance.Id**.

-   ![](./media/image150.png){width="5.833333333333333in" height="4.511111111111111in"}

2.  Switch to your workspace on the left navigation pane and select **+ New item** from the top menu.

-   ![](./media/image151.png){width="5.833333333333333in" height="3.0570647419072614in"}

3.  In the dialog, search for and select **Data agent**.

-   ![](./media/image152.png){width="5.833333333333333in" height="2.248043525809274in"}

4.  Name the agent `field-services-agent`.

-   ![](./media/image153.png){width="5.833333333333333in" height="3.4561646981627296in"}

5.  In the **Explorer** panel, select **Add Data \> Data Source**.

-   ![](./media/image154.png){width="5.833333333333333in" height="2.9610039370078742in"}

6.  In the **Add data source** dialog, select the **Semantic model** you created in Task 1 and select **Add**.

-   ![](./media/image155.png){width="5.833333333333333in" height="3.536169072615923in"}

7.  In the explorer panel, select the tables you want the agent to have access to. Check the boxes next to **ServicePros**, **WorkOrders**, and **Comments**.

8.  Select **Agent instructions** in the toolbar and add the following domain context, deleting any placeholder text:

-   ![](./media/image156.png){width="5.833333333333333in" height="3.15in"}

    `This is a field-services work-order management app. Service Pros perform jobs at customer addresses. WorkOrders have a status (pending, assigned, in_progress, completed, needs_followup, cancelled) and may be assigned to one ServicePro. Use Scheduled date for time-based questions about when jobs happen.`

    ![](./media/image157.png){width="5.833333333333333in" height="2.7571609798775154in"}

9.  Close the Agent Instructions editor.

-   \[!Note\] Agent instructions guide how the agent plans and words its answers. For this semantic model source, the business rules that affect the **DAX** come from **Prep data for AI** (Task 2).

### Task 4: Query the agent with natural-language questions

Use the agent\'s chat interface to ask questions about your seeded production data.

1.  Check the boxes next to **ServicePros**, **WorkOrders**, and **Comments**.

-   ![](./media/image158.png){width="5.833333333333333in" height="3.0161384514435694in"}

2.  In the agent chat pane, ask the following questions one at a time and review the results:

-   `How many work orders do we have in total?`

    ![](./media/image159.png){width="5.833333333333333in" height="2.9674671916010498in"}

3.  For each response, expand the steps completed to see the generated DAX query and the returned answer.

-   ![](./media/image160.png){width="5.833333333333333in" height="3.2164698162729657in"}

    `How many work orders are assigned to each Service Pro?`

    ![](./media/image161.png){width="5.833333333333333in" height="2.9864424759405073in"}

    ![](./media/image162.png){width="5.833333333333333in" height="3.1440234033245846in"}

    `List the work orders scheduled in April 2026, with their status and Service Pro.`

    > \[!Note\] The sample data ends on April 30, 2026, so a question about \"the next 7 days\" returns no rows.

    ![](./media/image163.png){width="5.833333333333333in" height="3.056580271216098in"}

    ![](./media/image164.png){width="5.833333333333333in" height="3.319050743657043in"}

    `Which Service Pros have plumbing in their skills and have no in-progress jobs?`

    `How many open work orders does each Service Pro have?`

    > \[!Note\] Expand the steps and check that the DAX treats \"open\" as pending, assigned, in_progress, and needs_followup. That rule comes from the AI instructions that you added in Task 2.

    ![](./media/image165.png){width="5.833333333333333in" height="2.983837489063867in"}

    ![](./media/image166.png){width="5.833333333333333in" height="3.0112128171478565in"}

4.  Publish the data agent by selecting **Publish** from the top toolbar. Once published, the agent can be accessed from other Fabric experiences such as notebooks and the standalone Copilot experience.

-   ![](./media/image167.png){width="5.833333333333333in" height="2.8977821522309712in"}

5.  In the publish dialog, provide the following description for the agent:

-   `This agent answers questions about field service work orders, including assigned service professionals, job statuses, and scheduled dates.`

    ![](./media/image168.png){width="5.833333333333333in" height="3.8970931758530183in"}

    ![](./media/image169.png){width="5.833333333333333in" height="5.303029308836395in"}

    > \[!Tip\] The description is important as it helps other agents and copilot experiences understand the agent\'s purpose and capabilities. A clear description improves the chances of the agent being recommended for relevant questions.

6.  Select the **Standalone Copilot** from the left navigation pane.

-   ![](./media/image170.png){width="5.833333333333333in" height="4.345705380577428in"}

7.  In the Copilot text input, ask a question that the agent should be able to answer, such as:

-   `Which Service Pro has the most completed jobs?`

    ![](./media/image171.png){width="5.833333333333333in" height="3.4265726159230097in"}

    ![](./media/image172.png){width="5.833333333333333in" height="3.0776870078740157in"}

## Exercise 9: Clean up resources

1.  Select your workspace, the **Fabric-Apps@lab.LabInstance.Id** from the left-hand navigation menu. It opens the workspace item view.

-   ![](./media/image173.png){width="5.833333333333333in" height="3.5241316710411197in"}

2.  Select the \... option under the workspace name and select **Workspace settings**.

-   ![](./media/image174.png){width="5.833333333333333in" height="2.5289009186351707in"}

3.  Navigate to the bottom of the General tab and select **Remove this workspace**.

-   ![](./media/image175.png){width="5.833333333333333in" height="2.9378608923884513in"}

    ![](./media/image176.png){width="5.833333333333333in" height="1.5970220909886264in"}

    ![](./media/image177.png){width="5.833333333333333in" height="1.7475120297462816in"}

    ![](./media/image178.png){width="5.833333333333333in" height="3.0818963254593177in"}

## Summary

In this lab, you successfully developed and deployed the ZAVA Interior Designing application using Microsoft Fabric and Rayfin. You learned how to rapidly create a modern business application with managed authentication, database services, and deployment capabilities. Using GitHub Copilot, you enhanced the application with additional functionality while minimizing manual development effort.

You also explored Microsoft Fabric Intelligence capabilities by creating Semantic Models and Fabric Data Agents that enable natural language analysis of operational data. You prepared the semantic model for AI with Prep data for AI, so that the data agent applies your business rules when it generates DAX. The completed solution demonstrates how organizations can build intelligent, data-driven applications that combine transactional workflows, AI-assisted development, and conversational analytics within a unified Microsoft Fabric environment.
