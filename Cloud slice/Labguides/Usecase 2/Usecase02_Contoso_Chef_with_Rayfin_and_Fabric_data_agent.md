# Use Case 02: Build and deploy the Contoso Chef application with Rayfin, and analyze its data with a Fabric data agent

## Scenario

**Contoso Chef** is a recipe-sharing platform for home cooks. Members discover recipes from around the world, save their own private recipes, upload cover images, and like and comment on each other's dishes.

The Contoso Chef engineering team wants to ship new features quickly without running its own servers, databases, identity provider, and web hosting. The team has chosen **Rayfin on Microsoft Fabric**: the developers describe the app's data and file storage in TypeScript, and one Rayfin command provisions a managed backend in a Fabric workspace, with a **SQL database**, a **data API** protected by access policies, **file storage** in OneLake, **Microsoft Entra single sign-on**, and **static web hosting**.

The product and community team also wants answers about how the platform is used: *How many recipes are available? Which recipes use garlic? Which cuisine is the most popular?* Because the app's data already lives in Fabric, the team can answer these questions in natural language with a **Fabric data agent**, without building reports or exporting data.

You're a **developer** at Contoso Chef. Your job is to deploy the app to Fabric with Rayfin, run it locally against the same backend, add a recipe, redeploy changes, inspect where the app keeps its data, and build a data agent over the app's database.

## Introduction

Building a modern application usually means managing many services: authentication, databases, APIs, file storage, and hosting. **Rayfin** removes this work. You define entities (tables) in **rayfin/data** and file folders in **rayfin/storage** with TypeScript decorators, and the Rayfin CLI turns them into a managed backend in your Fabric workspace. Local development and the deployed app share the same backend, so what you test locally is what your users get.

A **Fabric data agent** lets people ask questions about data in plain language. The agent chooses a data source, generates a query (SQL for a SQL database), runs it, and returns an answer that you can trace back to the query. In this lab, you use the latest data agent features: the **preview runtime**, **Build agent with AI** to generate data source guidance, and **data source topics** that teach the agent Contoso Chef's business rules.

## Objectives

By completing this lab, you will be able to:

- Create a Microsoft Fabric workspace and prepare the development tools.
- Fork and clone the Contoso Chef source code, install its dependencies, and sign in to Rayfin.
- Deploy the app and its managed backend to Fabric with **npx rayfin up**.
- Open the deployed app and run it locally against the same Fabric backend, with Microsoft Entra sign-in.
- Create a recipe with a cover image, and redeploy the app, the frontend only, or the database schema only.
- Inspect the app's SQL database in the Fabric portal, and explain how Rayfin access policies differ from direct SQL access.
- Create a Fabric data agent over the app's SQL database, and improve it with the preview runtime, agent instructions, **Build agent with AI**, and data source topics.
- Test and publish the data agent.

## Architecture

![Architecture](media/image1.png)

| Component                                        | Role in the lab                                                                                   |
|--------------------------------------------------|---------------------------------------------------------------------------------------------------|
| GitHub repository **rayfin-on-microsoft-fabric** | Source code of the Contoso Chef app (React + Vite frontend and Rayfin schema)                     |
| Visual Studio Code and the **Rayfin CLI**        | Sign in, deploy, redeploy, and run the app locally                                                |
| App item **contoso-chef**                        | Hosts the web app and its data API, with Microsoft Entra sign-in                                  |
| SQL database **contoso-chef**                    | Tables **Recipes**, **Likes**, **Comments**, and **Users**, plus the **storage** schema for files |
| Data agent **Rayfin_agent**                      | Answers questions about the app's recipes in natural language                                     |

## Prerequisites

- **Node.js 20 or later**, **npm**, **Git**, and **Visual Studio Code** are installed on the lab VM.
- A Microsoft Fabric capacity and the lab user, provided by the lab environment.
- A **GitHub account**. If you don't have one, create it in Task 0.
- The cover image file **Steamed Rice** in **C:\LabFiles** on the lab VM.

> [!Note] The Contoso Chef sample is pinned to Rayfin **1.36.x**, which runs on Node.js 20 or later. New projects that you scaffold with **npm create @microsoft/rayfin@latest** (as in Use Case 1) use Rayfin 2.x and need Node.js 22.13 or later.

## Task 0: Create a GitHub account

Skip this task if you already have a GitHub account.

1.  Open the browser, go to +++https://github.com/+++, and select **Sign up**.

    ![Task 0, step 1](media/image2.png)

2.  On the **Sign up to GitHub** page, enter your **Email**, a **Password**, and a unique **Username**, and select **Continue**.

    ![Task 0, step 2](media/image3.png)

3.  Complete the verification puzzle. On the **Confirm your email address** page, enter the code that GitHub sent to your email, and select **Continue**.

    ![Task 0, step 3](media/image4.png)

4.  On the **Sign in to GitHub** page, enter your username or email address and password, and select **Sign in**.

    ![Task 0, step 4](media/image5.png)

## Task 1: Create a Fabric workspace

In this task, you create the Fabric workspace that holds every item of this lab: the **contoso-chef** app, its SQL database, and the data agent.

1.  Open a new browser tab, go to +++https://app.fabric.microsoft.com/+++, enter the username below, and select **Submit**.

    |                       |                                                     |
    |-----------------------|-----------------------------------------------------|
    | Username              | +++@lab.CloudPortalCredential(User1).Username+++    |
    | Temporary Access Pass | +++@lab.CloudPortalCredential(User1).AccessToken+++ |

    ![Task 1, step 1](media/image6.png)

2.  On the **Enter Temporary Access Pass** page, enter the Temporary Access Pass, and select **Sign in**.

    ![Task 1, step 2](media/image7.png)

3.  If the Power BI home page opens, select the experience switcher at the bottom left, and select **Fabric**.

    ![Task 1, step 3](media/image8.png)

4.  On the **Welcome to Fabric** page, select the **New workspace** tile.

    ![Task 1, step 4](media/image9.png)

5.  In the **Create a workspace** pane, enter +++Rayfin-Fabric@lab.LabInstance.Id+++ as the **Name**, confirm that **This name is available** appears, and expand **Advanced**.

    ![Task 1, step 5](media/image10.png)

6.  Under the workspace type, select **Fabric**. Under **Details**, keep the Fabric capacity of the lab, and select **Apply**.

    ![Task 1, step 6](media/image11.png)

7.  The new, empty workspace opens.

    ![Task 1, step 7](media/image12.png)

8.  In the browser address bar, copy the **workspace ID**: the GUID after **/groups/** (for example, **https://app.fabric.microsoft.com/groups/0db46f22-....** ). Save it in Notepad. You need it in Task 6.

    ![Task 1, step 8](media/image13.png)

## Task 2: Fork the lab repository

1.  In the browser, go to +++https://github.com/technofocus-pte/rayfin-on-microsoft-fabric+++. If GitHub asks you to sign in, enter your GitHub username or email address and password, and select **Sign in**.

    ![Task 2, step 1](media/image14.png)

2.  On the **rayfin-on-microsoft-fabric** repository page, select **Fork**.

    ![Task 2, step 2](media/image15.png)

3.  On the **Create a new fork** page, keep your account as the **Owner** and **rayfin-on-microsoft-fabric** as the **Repository name**, keep **Copy the main branch only** selected, and select **Create fork**.

    ![Task 2, step 3](media/image16.png)

4.  In your fork, select **Code**. On the **Local** tab, under **HTTPS**, select the **Copy** icon next to the repository URL. Save the URL in Notepad.

    ![Task 2, step 4](media/image17.png)

## Task 3: Prepare Visual Studio Code and validate the tools

1.  In the Windows search box, enter +++Visual Studio Code+++, and select **Visual Studio Code**.

    ![Task 3, step 1](media/image18.png)

2.  In Visual Studio Code, select **Sign In** in the upper-right corner.

    ![Task 3, step 2](media/image19.png)

3.  In the **Sign in to use GitHub Copilot** dialog, select **Continue with GitHub**.

    ![Task 3, step 3](media/image20.png)

4.  In the browser, on the **Sign in to GitHub to continue to Visual Studio Code** page, enter your GitHub username or email address and password, and select **Sign in**.

    ![Task 3, step 4](media/image21.png)

5.  On the **Authorize Visual Studio Code** page, select **Continue**.

    ![Task 3, step 5](media/image22.png)

6.  When the browser shows **This site is trying to open Visual Studio Code**, select **Open**.

    ![Task 3, step 6](media/image23.png)

7.  In Visual Studio Code, select **... (More)** on the menu bar, and select **Terminal \> New Terminal**.

    ![Task 3, step 7](media/image24.png)

8.  In the terminal, run the following commands to go to the **Labfiles** folder:

    +++cd C:\Labfiles+++

    ![Task 3, step 8](media/image25.png)

9.  Run the following commands, one at a time, and confirm that each one returns a version number:

    +++node --version+++

    +++npm --version+++

    +++git --version+++

    +++copilot --version+++

    ![Task 3, step 9](media/image26.png)

## Task 4: Get the source code

1.  In the terminal, run the following command to clone your fork. Replace **\<youraccount\>** with your GitHub username, or paste the URL that you copied in Task 2.

    +++git clone https://github.com/\<youraccount\>/rayfin-on-microsoft-fabric.git+++

    ![Task 4, step 1](media/image27.png)

2.  Run the following command to go to the repository folder:

    +++cd rayfin-on-microsoft-fabric+++

    ![Task 4, step 2](media/image28.png)

3.  Run the following command to go to the app's **src** folder. Run all remaining commands from this folder.

    +++cd src+++

    ![Task 4, step 3](media/image29.png)

> [!Note] If you run a Rayfin command from the repository root instead of **src**, npm returns the error **E404 Not Found - GET https://registry.npmjs.org/rayfin**. Run **cd src** and try again.

## Task 5: Install dependencies and sign in to Rayfin

1.  In the terminal, run the following command to install the packages that the app needs, such as React, Vite, and the Rayfin CLI:

    +++npm install+++

2.  Wait until the command finishes. It reports the number of packages added. You can ignore the **vulnerabilities** and **install-scripts** warnings in this lab.

    ![Task 5, step 2](media/image30.png)

3.  Run the following command to sign in to Rayfin:

    +++npx rayfin login+++

    ![Task 5, step 3](media/image31.png)

4.  Complete the sign-in in the browser window that opens with the lab user. The terminal shows **Signed in successfully** with your **User** and **Tenant**.

    ![Task 5, step 4](media/image32.png)

> [!Note] If your account has access to more than one Fabric tenant, sign in to the correct tenant with **npx rayfin login --tenant \<tenant-id\>**.

## Task 6: Deploy the backend and the app

1.  Run the following command. Replace **\<workspace-id\>** with the workspace ID that you saved in Task 1.

    +++npx rayfin up --workspace-id \<workspace-id\>+++

    ![Task 6, step 1](media/image33.png)

2.  Rayfin creates the Rayfin item **contoso-chef** in your workspace and applies the runtime settings.

    ![Task 6, step 2](media/image34.png)

    This single command:

    - Creates a Rayfin item (the **contoso-chef** app) in your Fabric workspace.
    - Applies the database schema to a new SQL database.
    - Builds the Vite frontend and deploys the static site.
    - Writes the live URLs and the publishable key to a new **.env.fabric** file.

    The first deployment can take a few minutes.

3.  Wait until the terminal shows **Project "contoso-chef" is now deployed to Fabric!** and the **Deployment details**.

    ![Task 6, step 3](media/image35.png)

4.  Under **Next steps**, copy the URL after **Your app is live at** (for example, **https://zesty-cave-....webapp.fabricapps.net**), and save it in Notepad. This is the app's **hosting URL**.

    ![Task 6, step 4](media/image36.png)

## Task 7: Open and verify the deployed app

1.  In the terminal, run the following command to check the deployment:

    +++npx rayfin up status+++

2.  Review the output: the **AppBackend** type, the **SQL Database** **contoso-chef**, the **Endpoint Health** status **Reachable**, and the **Deployment registry** values.

    ![Task 7, step 2](media/image37.png)

3.  In the Fabric portal, open the **Rayfin-Fabric@lab.LabInstance.Id** workspace. Notice the **contoso-chef** app, with its **SQL analytics endpoint** and **SQL database**.

    ![Task 7, step 3](media/image38.png)

4.  Select the **contoso-chef** app.

    ![Task 7, step 4](media/image39.png)

5.  The app opens inside Fabric. On first sign-in, the app imports a catalogue of 100 recipes into the database. The banner **Importing sample recipes...** shows the progress; it takes about 30 seconds. The import runs only once, so it doesn't create duplicates when you open the app again.

    ![Task 7, step 5](media/image40.png)

6.  When the import finishes, scroll down to the **Discover** section to see the public recipes.

    ![Task 7, step 6](media/image41.png)

> [!Knowledge] Anonymous access isn't supported. Every visitor, including visitors of the Discover page and of unlisted recipe links, must sign in with Microsoft Entra.

## Task 8: Run the app locally against the deployed backend

1.  In the Visual Studio Code terminal, run the following command to start the app locally with hot reload:

    +++npm run dev+++

    ![Task 8, step 1](media/image42.png)

    The command creates **.env.local** from the deployment values and starts the Vite development server, connected to the same Fabric backend that you deployed in Task 6.

2.  Copy the **Local** URL from the terminal (**http://localhost:5173/**), and open it in a new browser tab.

    ![Task 8, step 2](media/image43.png)

3.  On the **Welcome back** page, select **Continue with Microsoft Fabric**.

    ![Task 8, step 3](media/image44.png)

4.  A sign-in pop-up window opens. If you're asked to sign in, use the same account as for Fabric.

    ![Task 8, step 4](media/image45.png)

5.  The app opens on **localhost:5173**, signed in with your account.

    ![Task 8, step 5](media/image46.png)

6.  Select **Discover** to see the public recipes. They come from the same SQL database in Fabric as the deployed app.

    ![Task 8, step 6](media/image47.png)

    ![Task 8, step 6](media/image48.png)

7.  In a new browser tab, open the **hosting URL** that you saved in Task 6, and select **Sign in**.

    ![Task 8, step 7](media/image49.png)

8.  On the **Welcome back** page, select **Continue with Microsoft Fabric**.

    ![Task 8, step 8](media/image50.png)

9.  The deployed app shows the same recipes as your local app, because both use the same Fabric backend.

    ![Task 8, step 9](media/image51.png)

## Task 9: Create a recipe with a cover image

1.  In the app, select **My recipes**. The page shows **No recipes yet**. Select **Create a recipe** (or **+ New recipe**).

    ![Task 9, step 1](media/image52.png)

2.  On the **New recipe** page, under **Basics**, enter the following values:

    | Field          | Value                                                                                          |
    |----------------|------------------------------------------------------------------------------------------------|
    | Name           | +++steamed rice+++                                                                             |
    | Description    | +++Fluffy, fool-proof steamed white rice — a simple side that pairs with almost anything.+++ |
    | Type           | **main**                                                                                       |
    | Visibility     | **Private — only me** (default)                                                              |
    | Cuisine        | +++Global / Asian+++                                                                           |
    | Origin country | Leave empty, or enter a country                                                                |

    ![Task 9, step 2](media/image53.png)

3.  Under **Timing & yield**, enter **Servings** +++4+++, **Prep (min)** +++15+++, **Cook (min)** +++30+++, and **Difficulty (1-3)** +++1+++. The form shows **Total time: 45 min**.

    ![Task 9, step 3](media/image54.png)

4.  Under **Ingredients**, select **+ Add ingredient** for each ingredient, and enter the amount, unit, and name:

    | Amount | Unit | Ingredient                            |
    |--------|------|---------------------------------------|
    | 1      | cup  | +++white rice (basmati or jasmine)+++ |
    | 2      | cup  | +++water+++                           |
    | 1/2    | tsp  | +++salt+++                            |

5.  Under **Steps**, enter each step in its own box:

    - +++Rinse the rice under cold water until it runs clear, to remove excess starch.+++

    - +++Add rice, water, and salt to a pot; bring to a boil uncovered.+++

    - +++Reduce heat to low, cover tightly, and simmer for 15 minutes without lifting the lid.+++

    - +++Remove from heat and let it rest, covered, for 5 minutes.+++

    - +++Fluff with a fork before serving.+++

    ![Task 9, step 5](media/image55.png)

6.  Scroll down to **Cover image (optional)**, and select **Choose File**.

    ![Task 9, step 6](media/image56.png)

7.  In the **Open** dialog, go to **C:\LabFiles**, select the **Steamed Rice** image, and select **Open**.

    ![Task 9, step 7](media/image57.png)

8.  Confirm the image preview, and select **Save recipe**.

    ![Task 9, step 8](media/image58.png)

9.  The recipe page opens with the **PRIVATE** tag, your name as the author, and the cover image. Optionally, select the like button and add a comment.

    ![Task 9, step 9](media/image59.png)

## Task 10: Redeploy after changes

Rayfin lets you redeploy everything, or only the part that changed.

1.  In the Visual Studio Code terminal, press **Ctrl + C** to stop the local development server. Then run the following command to redeploy the backend and the frontend:

    +++npx rayfin up+++

    ![Task 10, step 1](media/image60.png)

2.  To redeploy only the frontend (the static web app) after UI changes, run:

    +++npx rayfin up staticapp deploy+++

    The output ends with **Static content deployed** and the **Hosting URL**.

    ![Task 10, step 2](media/image61.png)

3.  To apply only database schema changes, run:

    +++npx rayfin up db apply+++

    The output analyzes each entity field and ends with **Configuration applied successfully**.

    ![Task 10, step 3](media/image62.png)

4.  Open the hosting URL in the browser, and select **My recipes**.

    ![Task 10, step 4](media/image63.png)

5.  Verify that your **steamed rice** recipe is still there with the **PRIVATE** tag. Redeploying doesn't remove data.

    ![Task 10, step 5](media/image64.png)

    ![Task 10, step 5](media/image65.png)

6.  In the Fabric portal, open the **Rayfin-Fabric@lab.LabInstance.Id** workspace, select the **contoso-chef** app, and select **My recipes**. The app in Fabric shows the same recipe.

    ![Task 10, step 6](media/image66.png)

## Task 11: Inspect the app's data in Fabric

In this task, you look at where Rayfin keeps the app's records. Rayfin turns the classes in **rayfin/data** into tables in a **SQL database in Fabric**, and the **@blob** folders in **rayfin/storage** into file storage.

1.  In Visual Studio Code, select **File \> Open Folder**, open **C:\Labfiles\rayfin-on-microsoft-fabric**, and in the **Explorer**, open **src \> rayfin \> data \> Recipe.ts**.

2.  Review the **@authenticated** policy. A signed-in user can see a recipe when they created it (**claims.sub.eq(item.user_id)**) or when its **visibility** isn't **private**. Notice also that **ingredients**, **steps**, and **allergens** are stored as JSON text.

    ![Task 11, step 2](media/image67.png)

3.  Open **src \> rayfin \> storage \> RecipeImage.ts**. The **RecipeImage** folder uses **@blob()** and **@authenticated('\*')** without a policy, so every signed-in user can read and upload cover images.

    ![Task 11, step 3](media/image68.png)

4.  In the Fabric portal, open the **Rayfin-Fabric@lab.LabInstance.Id** workspace. Notice the **SQL analytics endpoint** and the **SQL database** that **npx rayfin up** created under the **contoso-chef** app.

    ![Task 11, step 4](media/image69.png)

5.  Select the **contoso-chef** SQL database.

    ![Task 11, step 5](media/image70.png)

    > [!Alert] The banner **This is a child item of a Fabric App. Please do not edit the schema in the portal since it can break the app** appears. In this task, you only read data.

6.  In the **Explorer**, notice the two schemas: **dbo** (the app's tables) and **storage** (file metadata). On the ribbon, select **New Query**.

    ![Task 11, step 6](media/image71.png)

7.  Enter the following query, and select **Run**. It lists the app's tables.

    ```sql
    SELECT TABLE_SCHEMA, TABLE_NAME
    FROM INFORMATION_SCHEMA.TABLES
    ORDER BY TABLE_SCHEMA, TABLE_NAME;
    ```

8.  On the **Results** tab, verify the tables **dbo.Comments**, **dbo.Likes**, **dbo.Recipes**, and **dbo.Users**, and the **storage** table **objects**.

    ![Task 11, step 8](media/image72.png)

9.  Replace the query with the following query, and select **Run**:

    +++SELECT visibility, COUNT(\*) AS recipes FROM dbo.Recipes GROUP BY visibility;+++

10. Verify that the result shows **100 public** recipes (the seeded catalogue) and **1 private** recipe (the recipe that you created in Task 9).

    ![Task 11, step 10](media/image73.png)

> [!Important] Rayfin access policies (**@authenticated** with **policy**) are enforced by the app's data API, not by the SQL database. A workspace member who queries the database directly, or a data agent that you connect to it, can see **every** row, including other users' **private** recipes. Give workspace access only to people who should see all the app's data. In the next task, you use agent instructions to focus answers on public recipes; instructions guide the agent, but they aren't a security boundary.

## Task 12: Create and improve a data agent

In this task, you create a Fabric data agent over the app's SQL database, and improve it with the preview runtime, agent instructions, **Build agent with AI**, and data source topics.

### Create the data agent

1.  In the left navigation pane, select the **Rayfin-Fabric@lab.LabInstance.Id** workspace.

    ![Task 12, step 1](media/image74.png)

2.  Select **+ New item**. In the **New item** pane, enter +++data agent+++ in the search box, and select **Data agent**.

    ![Task 12, step 2](media/image75.png)

3.  In the **Create data agent** dialog, enter +++Rayfin_agent+++, and select **Create**.

    ![Task 12, step 3](media/image76.png)

4.  On the **Build your data agent** page, select **Add a data source**.

    ![Task 12, step 4](media/image77.png)

5.  In the **OneLake catalog** (**Add a data source**), select the **contoso-chef** SQL database, and select **Add**.

    ![Task 12, step 5](media/image78.png)

6.  The database appears in the **Explorer** with the message **No tables selected yet**.

    ![Task 12, step 6](media/image79.png)

7.  Expand **contoso-chef \> Schemas \> dbo \> Tables**, and select the check boxes of all tables: **Comments**, **Likes**, **Recipes**, and **Users**.

    ![Task 12, step 7](media/image80.png)

### Switch to the preview runtime

8.  On the ribbon, open the **Runtime** list, which shows **Standard**, and select **Preview runtime**.

    ![Task 12, step 8](media/image81.png)

> [!Note] The **preview runtime** contains the latest data agent improvements before they become generally available: **Advanced NL2SQL** (multi-step reasoning and clarifying questions for ambiguous requests), results of up to **1,000 rows**, and two settings for SQL sources: **schema object descriptions** and **topics**. Use the standard runtime for production agents.

### Add agent instructions

9.  On the ribbon, select **Agent instructions**, and paste the following text into the **Agent instructions** box:

    ```text
    You answer questions about the Contoso Chef recipe-sharing app.
    Unless the user explicitly asks about private or unlisted recipes, include only recipes where visibility = 'public'.
    A recipe's likes are the rows in the Likes table with the same recipe_id. Comments are the rows in the Comments table with the same recipe_id.
    Show recipe names, not IDs. Never show user_id or recipe_user_id values.
    ```

    ![Task 12, step 9](media/image82.png)

10. The instructions are saved automatically. Select the tab icon above the chat pane, and select **Close all** to close the **Agent instructions** tab.

    ![Task 12, step 10](media/image83.png)

### Generate data source instructions with Build agent with AI

**Build agent with AI** explores the schema, runs **read-only** test queries, and proposes data source descriptions, data source instructions, agent instructions, and example queries. It saves a proposal only when you reply **save**.

11. On the ribbon, select **Build agent with AI**.

    ![Task 12, step 11](media/image84.png)

12. Enter the following prompt, and select **Send**:

    +++Explore the schema of the contoso-chef database. Explain how Recipes, Likes and Comments are joined, and how the JSON columns ingredients, steps and allergens are structured. Run read-only sample queries to check.+++

    ![Task 12, step 12](media/image85.png)

13. Review the answer. The assistant explains the joins and the JSON columns, and reports that there are no **Likes** or **Comments** rows yet, so it can't demonstrate those joins with data.

    ![Task 12, step 13](media/image86.png)

14. Enter the following prompt, and select **Send**:

    +++Generate a Data Source Description and Data Source Instructions for the contoso-chef database. Include the join keys, how to read the JSON columns with OPENJSON, and that total time is prepTimeMinutes + cookTimeMinutes. Don't change the Agent Instructions.+++

    ![Task 12, step 14](media/image87.png)

15. Review the proposal. The assistant ends with **Ready to save? Reply "save" to write this configuration, or tell me what you'd like to change.** Enter +++save+++, and select **Send**.

    ![Task 12, step 15](media/image88.png)

16. The assistant confirms that the **Data Source Instructions** are saved. If it says that the next pending item is the **Data Source Description**, enter +++save+++ again to save it too.

    ![Task 12, step 16](media/image89.png)

> [!Important] During the preview, saving a proposal **replaces** the existing configuration block of that type. If the assistant proposes new **Agent Instructions**, don't save them, so that you keep the instructions that you added in step 9.

### Add data source topics

**Topics** hold subject-based guidance. The agent searches the topics and uses only the relevant ones for each question. You create three topics.

17. In the **Explorer**, select the **Setup** tab. Under **contoso-chef**, select **Data source topics**.

    ![Task 12, step 17](media/image90.png)

18. The page shows **No topics added yet for contoso-chef**. Select **New topic**.

    ![Task 12, step 18](media/image91.png)

19. In the **New topic** dialog, enter +++Recipe popularity+++ as the **Topic name**, and select **Create**.

    ![Task 12, step 19](media/image92.png)

20. Paste the following text into the topic editor. The topic is saved automatically.

    ```markdown
    ## Recipe popularity
    - Popularity = number of rows in Likes per recipe (Likes.recipe_id = Recipes.id).
    - Comment activity = number of rows in Comments per recipe (Comments.recipe_id = Recipes.id).
    - Rank recipes by likes, then by comments. Show recipe name, cuisine, likes and comments.
    ```

    ![Task 12, step 20](media/image93.png)

21. Select **...** next to **Data source topics**, and select **New topic**.

    ![Task 12, step 21](media/image94.png)

22. Enter +++Ingredients and allergens+++ as the **Topic name**, and select **Create**.

    ![Task 12, step 22](media/image95.png)

23. Paste the following text into the topic editor:

    ```markdown
    ## Ingredients and allergens
    - Recipes.ingredients is a JSON array of objects with name, amount, unit and notes.
      To find recipes that use an ingredient, use
      OPENJSON(Recipes.ingredients) WITH (name nvarchar(200) '$.name') and compare names with LIKE, case-insensitive.
    - Recipes.allergens is a JSON array of strings, for example ["egg","gluten"]. '[]' means no allergens.
      To find recipes without an allergen, exclude recipes where OPENJSON(Recipes.allergens) contains that value.
    ```

    ![Task 12, step 23](media/image96.png)

24. Select **...** next to **Data source topics**, and select **New topic** again.

    ![Task 12, step 24](media/image97.png)

25. Enter +++Cooking time and difficulty+++ as the **Topic name**, and select **Create**.

    ![Task 12, step 25](media/image98.png)

26. Paste the following text into the topic editor:

    ```markdown
    ## Cooking time and difficulty
    - Total time in minutes = prepTimeMinutes + cookTimeMinutes. "Quick" means a total time of 30 minutes or less.
    - difficulty is an integer; a higher value means a harder recipe.
    ```

    ![Task 12, step 26](media/image99.png)

27. On the ribbon, select **Test data agent**. Verify that **Data source topics** shows the three topics: **Cooking time and difficulty**, **Ingredients and allergens**, and **Recipe popularity**.

    ![Task 12, step 27](media/image100.png)

### Test the data agent

28. In the chat box, enter +++How many recipes are available in the Contoso Chef application?+++, and select **Send**.

    ![Task 12, step 28](media/image101.png)

29. The agent counts only public recipes, as the agent instructions say, and returns **100 public recipes**.

    ![Task 12, step 29](media/image102.png)

30. Enter +++What are the newest recipes added to the platform?+++, and select **Send**.

    ![Task 12, step 30](media/image103.png)

31. The agent lists the 10 newest public recipes, such as **Mercimek Corbasi**, **Menemen**, and **Pisco Sour**.

    ![Task 12, step 31](media/image104.png)

32. Enter +++Which cuisine is most popular among users?+++, and select **Send**.

    ![Task 12, step 32](media/image105.png)

33. Review the answer. Because the catalogue has no likes yet, the agent can report that all cuisines are tied with **0 likes**. When you ask again, it might measure popularity by the number of recipes instead (for example, **American, with 13 recipes**).

    ![Task 12, step 33](media/image106.png)

    > [!Note] On the preview runtime, the agent might ask a **clarifying question** when a request is ambiguous, for example which kind of popularity you mean. Answer it and review the result.

34. Test the **Ingredients and allergens** topic. Enter +++Which recipes use garlic?+++, and select **Send**.

    ![Task 12, step 34](media/image107.png)

35. When the answer appears, select **Expand response**.

    ![Task 12, step 35](media/image108.png)

36. On the **Data** tab of the **Response** pane, verify the **11** public recipes that use garlic, such as **Baba Ghanoush**, **Bruschetta al Pomodoro**, and **Buffalo Wings**. On the **Steps completed** tab, you can check that the SQL uses **OPENJSON**, as the topic describes. Close the pane.

    ![Task 12, step 36](media/image109.png)

37. Optionally, test the other topics:

    - +++How many public recipes have no allergens?+++ (expected: 15 from the seeded catalogue)
    - +++List the quick gluten-free desserts.+++
    - +++Which 5 recipes have the most likes and comments?+++

38. Test the agent instructions. Enter +++How many private recipes are there, and who created them?+++, and select **Send**. The agent counts private recipes because you asked for them explicitly (**1**), and shows the creator's name, not a **user_id** value.

    ![Task 12, step 38](media/image110.png)

### Publish the data agent

39. On the ribbon, select **... (More options)**, and select **Publish**.

    ![Task 12, step 39](media/image111.png)

40. In the **Publish data agent** dialog, enter +++Answers questions about Contoso Chef recipes, ingredients, allergens, likes and comments.+++ in **Description of purpose and capabilities**. Keep **Also publish to the Agent Store in Microsoft 365 Copilot** set to **Off**, and select **Publish**.

    ![Task 12, step 40](media/image112.png)

41. Verify the notification **Successfully published data agent**. Select **View publishing details** to review the published agent.

    ![Task 12, step 41](media/image113.png)

> [!Important] A published data agent keeps the runtime that it was published with. For production agents, switch the runtime back to **Standard** and publish again.

## Task 13: Clean up resources

1.  In the left navigation pane, select the **Rayfin-Fabric@lab.LabInstance.Id** workspace.

    ![Task 13, step 1](media/image114.png)

2.  On the workspace page, select **Workspace settings** in the upper-right corner.

    ![Task 13, step 2](media/image115.png)

3.  On the **General** tab, scroll down to **Delete workspace**, and select **Remove this workspace**.

    ![Task 13, step 3](media/image116.png)

4.  In the **Delete workspace?** dialog, select **Delete**.

    ![Task 13, step 4](media/image117.png)

5.  The notification **Workspace deleted** appears.

    ![Task 13, step 5](media/image118.png)

> [!Note] Removing the workspace also removes the **contoso-chef** app, its SQL database, its stored cover images, and the **Rayfin_agent** data agent.

## Summary

In this lab, you built, deployed, and analyzed a full-stack application on Microsoft Fabric without managing any servers. You:

- Created a Fabric workspace, prepared Visual Studio Code, and forked and cloned the Contoso Chef source code.
- Deployed the app and its managed backend with one command, **npx rayfin up**, which created the **contoso-chef** app, its SQL database, its data API, its file storage, and its web hosting in Fabric.
- Signed in with Microsoft Entra, and ran the app locally against the same Fabric backend as the deployed app.
- Created a private recipe with a cover image, and redeployed the whole app, the frontend only, and the database schema only.
- Inspected the app's SQL database in the Fabric portal, found the **Recipes**, **Likes**, **Comments**, and **Users** tables, and learned that Rayfin policies protect the app's data API but not direct SQL access.
- Built the **Rayfin_agent** data agent over the app's database, and improved it with the preview runtime, agent instructions, data source instructions generated by **Build agent with AI**, and three data source topics.
- Tested the agent with business questions, checked the SQL behind its answers, and published it.

With Rayfin and Fabric, the Contoso Chef team ships features faster, keeps its app data in one governed platform, and gives the product and community team self-service answers about how the platform is used.
