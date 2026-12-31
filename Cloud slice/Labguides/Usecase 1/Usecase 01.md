---
title: "Usecase 01: Develop a CRUD-enabled Todo application with Rayfin in Fabric Apps"
---

*Create a Fabric App item, scaffold the project, add a Todo data model, build a to-do screen by hand, add file attachments with Rayfin Storage, and publish it to Microsoft Fabric.*

| **Item**       | **Details**                                                                                                            |
|:---------------|:-----------------------------------------------------------------------------------------------------------------------|
| Platform       | Microsoft Fabric - Fabric apps, Rayfin CLI 2.x                                                                         |
| Level          | Beginner - Intermediate                                                                                                |
| Approach       | Manual: Fabric portal + VS Code + PowerShell terminal. No GitHub Copilot.                                              |
| What you build | **Zava Training Team Tracker** - a to-do app with Microsoft Entra sign-in, per-user data and per-user file attachments |

## Scenario

The **Zava** training team tracks its lab preparation work (setting up environments, reviewing projects, publishing content) in spreadsheets and chat messages. Tasks get lost, and nobody can see what is still open.

The team wants a simple, secure **task tracker** that every team member can open in the browser, sign in to with their work account, and use to manage *their own* tasks. Because the team already uses Microsoft Fabric, they want the app, its data, and its sign-in to live in their Fabric workspace instead of on a separate web server and database.

The team also keeps checklists and screenshots for each task. They want to attach these files to the task itself, so the evidence lives next to the work, and each person sees only their own files.

In this lab, you are a **Zava** developer. You create a Fabric App item, scaffold a Rayfin project, define a secured **Todo** data model in which each user sees only their own rows, build the **Zava Training Team Tracker** screen, add secured file attachments with Rayfin Storage, and publish it to Fabric.

## Introduction

**Fabric apps** let TypeScript developers build full-stack applications that run on Microsoft Fabric. Each app is an **App** item in a Fabric workspace and is powered by **Rayfin**, which provides a managed SQL database, Microsoft Entra sign-in, an auto-generated data API, and hosting for the web frontend. You describe the backend in a configuration file and TypeScript classes, and the Rayfin CLI deploys it to Fabric.

Rayfin also provides **Storage**: managed file folders in OneLake that belong to your app. You declare a folder as a decorated TypeScript class, protect it with the same kind of access rule that you use for data, and upload, list, download, and delete files through the same typed client. You don't need a separate lakehouse or Azure Storage account.

In this lab, you do the work **by hand**: you edit every file yourself in VS Code and run every command yourself in the terminal, so you understand exactly what each piece does.

## Objectives

After completing this lab, you will be able to:

-   Create a Fabric workspace and an **App** item in the Fabric portal

-   Scaffold a Rayfin project with the CLI and explain its folder structure

-   Deploy a Fabric app with **npx rayfin up** and run it locally

-   Enable the data service and define a secured entity with decorators and row-level access policies

-   Register the entity in the data and shared packages and deploy the table to Fabric

-   Build a React screen that reads and writes data through the typed Rayfin client

-   Add a secured storage folder with **npx rayfin storage init**, and upload, download, list, and delete files through the typed Rayfin client

-   Publish the finished app and verify it in Fabric

**Important:** The portal command scaffolds a **starter shell**: Microsoft Entra sign-in, a Welcome page ("Your app is taking shape"), and an **empty** data model with the data service turned off. There is no to-do list yet. You build it yourself in Exercises 6 and 7.

**What you will do**

| **Exercise**                                 | **Outcome**                                                                        |
|:---------------------------------------------|:-----------------------------------------------------------------------------------|
| 1\. Prepare the environment                  | Node.js, VS Code, and the lab folder ready                                         |
| 2\. Create the workspace and App item        | A workspace and an App item in Fabric, and the CLI command to scaffold the project |
| 3\. Scaffold and explore the project         | Local project created and its folders understood                                   |
| 4\. Deploy the starter app                   | Backend and starter page published to Fabric                                       |
| 5\. Run the app locally                      | Starter page running at http://localhost:5173                                      |
| 6\. Add the Todo data model                  | Data service enabled and a Todo table deployed to Fabric                           |
| 7\. Build the to-do screen                   | Welcome page replaced by a working task tracker                                    |
| 8\. Add file attachments with Rayfin Storage | A secured **Attachment** storage folder deployed, and files attached to tasks      |
| 9\. Publish and verify                       | Task tracker with attachments live on its Fabric hosting URL                       |

**Architecture**

| **Layer**       | **Location in the project**     | **Role**                                                                            |
|:----------------|:--------------------------------|:------------------------------------------------------------------------------------|
| Configuration   | rayfin/rayfin.yml               | Turns services on or off: auth, data, static hosting, storage, functions            |
| Data model      | packages/data/src               | TypeScript classes with decorators that become SQL tables in Fabric                 |
| Storage folders | packages/storage/rayfin/storage | TypeScript classes with **\@blob** that become secured file folders in OneLake      |
| Shared contract | packages/shared/src/index.ts    | Record types that give the frontend type-safe access to each entity                 |
| Frontend        | packages/frontend/src           | React + Vite web app that calls the data and storage APIs through getRayfinClient() |
| Fabric          | Your workspace                  | App item, SQL database, file storage, Entra sign-in, and the hosted URL             |

**Note:** Fabric apps features change often. If a label or message differs slightly from this guide, follow what your portal and CLI show.

**Important:** The file **rayfin/.env** holds your publishable key, tenant ID, and workspace ID. Don't share screenshots of it, and don't commit it to source control.

## Exercise 1: Prepare the environment

### Task 1: Verify Node.js and create the lab folder

1.  If Node.js isn't installed, or if its version is earlier than **22.13**, install the current **LTS** version from +++https://nodejs.org+++. The current Rayfin template requires Node.js **22.13.0 or later**.

2.  In the Windows search box, type +++Visual Studio Code+++, and then select **Visual Studio Code**.

3.  In Visual Studio Code, select the **More Actions (...)** menu, select **Terminal**, and then select **New Terminal**.

    ![](./media/image1.png){width="5.833333333333333in" height="2.8210378390201223in"}

4.  Run the following commands to check the versions:

    +++node --version+++

    +++npm --version+++

5.  Verify that the Node.js version is **v22.13** or later. If you installed Node.js in step 1, close and reopen VS Code so that the terminal picks up the new version.

6.  Create the lab folder and go to it:

    +++mkdir C:\\LabFiles\\FabricApps+++

    +++cd C:\\LabFiles\\FabricApps+++

    ![](./media/image2.png){width="5.833333333333333in" height="3.9993460192475943in"}

**Note:** Keep this terminal open. You use it in Exercise 3.

## Exercise 2: Create the workspace and App item

### Task 1: Create a Fabric workspace

1.  Open your browser, go to +++https://app.fabric.microsoft.com/+++, and sign in with your credentials.

| **Username** | **+++@lab.CloudPortalCredential(User1).Username+++** |
|:-------------|:-----------------------------------------------------|
| **Password** | **+++@lab.CloudPortalCredential(User1).Password+++** |

    ![](./media/image3.png){width="5.833333333333333in" height="3.2552263779527557in"}

    ![](./media/image4.png){width="5.833333333333333in" height="4.760637576552931in"}

2.  If the portal opens in **Power BI**, select the experience switcher at the bottom left, and then select **Fabric**.

    ![](./media/image5.png){width="5.833333333333333in" height="4.648293963254593in"}

3.  Select **+ New workspace**.

    ![](./media/image6.png){width="5.833333333333333in" height="3.2434153543307085in"}

4.  In the **Create a workspace** pane, enter +++Rayfin-Fabric-Todoapp@lab.LabInstance.Id+++ as the **Name**, and then expand **Advanced**.

    ![](./media/image7.png){width="5.833333333333333in" height="4.766741032370954in"}

5.  Under **License mode**, select **Fabric**, verify the capacity under **Details**, and then select **Apply**.

    ![](./media/image8.png){width="5.833333333333333in" height="5.747741688538933in"}

6.  The workspace opens.

    ![](./media/image9.png){width="5.833333333333333in" height="3.7091885389326333in"}

7.  Copy the URL from the browser address bar and save it in Notepad. Remove everything after the workspace ID. The URL should look like **https://app.fabric.microsoft.com/groups/\<workspace-id\>**.

    ![](./media/image10.png){width="5.833333333333333in" height="2.66620406824147in"}

### Task 2: Create a Fabric App item

1.  In the workspace, select **+ New item**.

    ![](./media/image11.png){width="5.833333333333333in" height="3.7091885389326333in"}

2.  In the **New item** pane, enter +++app+++ in the search box, and then select **App**.

    ![](./media/image12.png){width="6.486444663167104in" height="4.4030041557305335in"}

**Note:** If **App** isn't listed, ask your administrator to enable the **Fabric apps** tenant setting, and then wait a few minutes.

3.  In the **New App** dialog, enter +++To do_App+++ as the **Name**, keep your workspace as the **Location**, and select **Create**.

    ![](./media/image13.png){width="5.833333333333333in" height="2.694931102362205in"}

4.  The App item opens and deploys its template. Wait until the deployment finishes. This takes a few minutes.

    ![](./media/image14.png){width="5.833333333333333in" height="2.7521522309711286in"}

5.  On the **Overview** page, under **Getting started**, find step **2 Set up your project**. Select the **Copy** icon to copy the scaffold command, and save it in Notepad.

    ![](./media/image15.png){width="6.5in" height="2.915277777777778in"}

6.  Review the other steps: **Edit the app** (**cd \<your-project-directory\>** and **npm run dev**) and **Publish your changes** (**npx rayfin up**). You run these commands in the next exercises.

    ![](./media/image16.png){width="6.5in" height="2.9472222222222224in"}

**Important:** Use the command exactly as copied from **your** portal. It contains your app name, the template name, and your workspace name, for example: **npm create \@microsoft/rayfin@latest -- "To do_App" --template blankapp --workspace "Rayfin-Fabric-Todoapp56478"**.

## Exercise 3: Scaffold and explore the project

### Task 1: Scaffold the project

1.  In the VS Code terminal, make sure you are in **C:\\LabFiles\\FabricApps**, and then paste and run the command you copied from the portal.

    ![](./media/image17.png){width="5.833333333333333in" height="3.030252624671916in"}

2.  If npm asks **Need to install the following packages: \@microsoft/create-rayfin ... Ok to proceed? (y)**, type **y** and press **Enter**.

    ![](./media/image18.png){width="5.833333333333333in" height="3.289225721784777in"}

3.  If a browser opens, sign in with your lab account. Wait until the CLI shows **Project created successfully!**

    ![](./media/image19.png){width="5.833333333333333in" height="3.3069247594050744in"}

4.  Go to the project folder and install the dependencies:

    +++cd to-do-app+++

    +++npm install+++

    ![](./media/image20.png){width="5.833333333333333in" height="2.8498392388451443in"}

**Note:** Warnings about moderate vulnerabilities or install scripts are expected for this sample. You don't need to run **npm audit fix**. If you see **EBADENGINE** warnings, your Node.js version is earlier than 22.13. Go back to Exercise 1 and update Node.js.

5.  In VS Code, select **File \> Open Folder**, open **C:\\LabFiles\\FabricApps\\to-do-app**, and review the project in the **Explorer**.

    ![](./media/image21.png){width="5.833333333333333in" height="3.5729155730533684in"}

6.  Select **More Actions (...) \> Terminal \> New Terminal** to open a terminal in the **to-do-app** folder.

    ![](./media/image22.png){width="5.833333333333333in" height="2.304209317585302in"}

7.  If prompted **Do you trust the authors of the files in this folder?**, select **Trust Folder & Continue**.

    ![](./media/image23.png){width="5.833333333333333in" height="3.098184601924759in"}

### Task 2: Understand the project layout

    to-do-app/
    ├── .agents/                 # example kits for AI agents (reference only)
    ├── packages/
    │   ├── data/src/index.ts    # data schema registration (empty at start)
    │   ├── shared/src/index.ts  # UniversalAppSchema record contracts
    │   └── frontend/src/        # React app: Welcome.tsx, hooks/, lib/
    ├── rayfin/
    │   ├── rayfin.yml           # backend configuration
    │   ├── .env                 # deployment values (do not share)
    │   └── .deployments.json    # deployment history
    ├── scripts/
    └── package.json

| **File**                                   | **What it does**                                                                                                             |
|:-------------------------------------------|:-----------------------------------------------------------------------------------------------------------------------------|
| rayfin/rayfin.yml                          | Configures the services. **data** starts with **enabled: false**; **auth** uses Microsoft Entra (**fabric: enabled: true**). |
| packages/data/src/index.ts                 | Exports **schema = \[\]**. Every entity must be registered here.                                                             |
| packages/shared/src/index.ts               | Defines **UniversalAppSchema**, which types **client.data.\<Entity\>** in the frontend.                                      |
| packages/frontend/src/Welcome.tsx          | The starter page ("Your app is taking shape"). You replace it in Exercise 7.                                                 |
| packages/frontend/src/lib/rayfin-client.ts | Exports **getRayfinClient()**, which returns the typed data client.                                                          |
| .agents/skills/data-modeling/kit/          | Reference examples (Item.ts, schema.ts). Read them, but don't edit them.                                                     |

**Note:** Both **packages/data/src** and **packages/shared/src** contain a file named **index.ts**. Before you edit either one, check the **breadcrumb** at the top of the VS Code editor to make sure you have the right file open.

**Important:** Don't edit **packages/frontend/src/lib/rayfin-client.ts** by hand. In Exercise 8, **npx rayfin storage init** replaces this file only if it is unchanged from the template.

## Exercise 4: Deploy the starter app

1.  Sign in to Fabric from the CLI (skip this step if you already signed in while scaffolding):

    +++npx rayfin login+++

    ![](./media/image24.png){width="5.833333333333333in" height="0.673076334208224in"}

2.  In the browser, select your lab account.

    ![](./media/image25.png){width="5.833333333333333in" height="3.2148140857392824in"}

3.  Verify that the terminal shows **Signed in successfully**.

    ![](./media/image26.png){width="5.833333333333333in" height="2.0902766841644795in"}

4.  Preview the deployment without changing anything:

    +++npx rayfin up --dry-run+++

    ![](./media/image27.png){width="5.833333333333333in" height="2.9752121609798774in"}

5.  Review the **Planned operations**, for example **Create or reuse Rayfin item "to-do-app" (AppBackend)** and **POST runtime settings (auth=true, data=false)**.

6.  Deploy the starter app:

    +++npx rayfin up+++

7.  Wait until the terminal shows **Project "to-do-app" is now deployed to Fabric!** and **Your app is live at: https://\<your-app\>.webapp.fabricapps.net**. Copy the URL to Notepad.

    ![](./media/image28.png){width="5.833333333333333in" height="2.9584525371828523in"}

8.  Check the deployment status:

    +++npx rayfin up status+++

    ![](./media/image29.png){width="5.833333333333333in" height="3.326022528433946in"}

9.  Open **rayfin/.env**. It now contains values such as **RAYFIN_PUBLIC_ITEM_ID** and **RAYFIN_PUBLIC_WORKSPACE_ID**, which shows that the deployment worked.

10. Select the hosting URL in the terminal (**Ctrl + click**). If VS Code asks **Do you want Code to open the external website?**, select **Open**.

    ![](./media/image30.png){width="5.833333333333333in" height="1.9661996937882764in"}

11. On the **Sign in to continue** page, select **Sign in** and sign in with your lab account.

    ![](./media/image31.png){width="5.833333333333333in" height="2.7595997375328083in"}

12. Verify that the starter page **Your app is taking shape** appears.

    ![](./media/image32.png){width="5.833333333333333in" height="2.546580271216098in"}

**Note:** The hosting URL is also added to **rayfin/rayfin.yml** under **allowedRedirectUris** (it ends in **.webapp.fabricapps.net**).

## Exercise 5: Run the app locally

1.  Start the development server:

    +++npm run dev+++

    ![](./media/image33.png){width="5.833333333333333in" height="2.557725284339458in"}

**Note:** **npm run dev** runs **rayfin dev**, which starts the frontend locally with Vite and connects it to your app's backend in Fabric. Wait until the terminal shows **VITE ... ready** and the **Local: http://localhost:5173/** URL.

2.  Hold **Ctrl** and select **http://localhost:5173/** in the terminal. Sign in if prompted.

    ![](./media/image34.png){width="5.833333333333333in" height="2.529761592300962in"}

3.  Verify that the starter Welcome page appears.

    ![](./media/image35.png){width="5.833333333333333in" height="2.966768372703412in"}

4.  In the terminal, press **Ctrl + C** to stop the server. If asked **Terminate batch job (Y/N)?**, type **Y**.

**Note:** You can ignore the **DeprecationWarning** and the **\[vite:react-swc\] We recommend switching...** messages. They are harmless.

## Exercise 6: Add the Todo data model

To add data to a Rayfin app, you enable the data service, declare the entity as a decorated TypeScript class, export it, add it to **UniversalAppSchema**, and register it in **schema**. Every entity also needs explicit access control.

### Task 1: Enable the data service in rayfin.yml

1.  In the **Explorer**, open **rayfin \> rayfin.yml**.

2.  Change the **data:** block so that it reads exactly like this. Set **enabled** to **true** and **add** the line **dialect: mssql**:

    ``` yaml
      data:
        enabled: true
        dialect: mssql
        path: packages/data
        buildCommand: npm run build
    ```

    ![](./media/image36.png){width="5.833333333333333in" height="2.4170614610673664in"}

3.  Check the indentation: **data:** must line up with **auth:** and **staticHosting:** (two spaces in), and the four lines under it are indented by four spaces. Use spaces, not tabs.

4.  Save the file (**Ctrl + S**).

For reference, the complete file should look like this. Your hosting URL and any values that the CLI added will be different:

    id: to-do-app
    name: To do_App
    version: 1.0.0
    services:
      auth:
        enabled: true
        fabric:
          enabled: true
          externalEntraExchange: true
        password:
          enabled: false
        allowedRedirectUris:
          - http://localhost:5173
          - http://127.0.0.1:5173
          - https://<your-app>.webapp.fabricapps.net
      data:
        enabled: true
        dialect: mssql
        path: packages/data
        buildCommand: npm run build
      staticHosting:
        enabled: true
        path: packages/frontend
        folder: dist
        buildCommand: npm run build:fabric
        indexDocument: index.html
        assetAccess: protected
        embedded:
          only: false
      storage:
        enabled: false
      functions:
        enabled: false

**Note:** In Rayfin 2.x, the file might not contain the **storage** and **functions** blocks yet. That's expected. Don't add them. Exercise 8 adds the **storage** block for you.

**Important:** Without **dialect: mssql**, the deployment fails with **Dialect is required when Data module is enabled**. If **data:** is indented too far, it fails with **Map keys must be unique**.

### Task 2: Create the Todo entity

1.  In the **Explorer**, expand **packages \> data**, right-click **src**, select **New File...**, and name the file +++Todo.ts+++.

    ![](./media/image37.png){width="5.833333333333333in" height="4.275640857392826in"}

    ![](./media/image38.png){width="5.833333333333333in" height="3.6911187664041996in"}

2.  Paste the following code and save the file:

    ``` tsx
    import { entity, role, uuid, text, boolean, date } from '@microsoft/rayfin-core';

    /**
     * A to-do item. Each signed-in user sees only their own items.
     */
    @entity()
    @role('authenticated', '*', {
      policy: (claims, item) => claims.sub.eq(item.owner_id),
    })
    export class Todo {
      @uuid() id!: string;
      @text({ min: 1, max: 200 }) title!: string;
      @text({ optional: true, max: 2000 }) notes?: string;
      @boolean({ default: false }) done!: boolean;
      @date() createdAt!: Date;
      @text({ max: 200 }) owner_id!: string;
    }
    ```

    ![](./media/image39.png){width="5.833333333333333in" height="2.7299332895888013in"}

**Note:** The screenshot shows an earlier version of the class. Use the code above.

3.  Review what each part does:

| **Part**                                  | **Meaning**                                                                                                        |
|:------------------------------------------|:-------------------------------------------------------------------------------------------------------------------|
| \@entity()                                | Turns the class into a database table                                                                              |
| \@role('authenticated', '\*', { policy }) | Only signed-in users can access the table, and only rows where **owner_id** matches their user ID (**claims.sub**) |
| max on every \@text                       | Required. Without it, the column becomes NVARCHAR(MAX) and the API fails with **Internal server error**.           |
| { optional: true }                        | Makes the column nullable. The TypeScript **?** on its own doesn't.                                                |

### Task 3: Register the entity in the data package

1.  Open **packages \> data \> src \> index.ts**. Check that the breadcrumb shows **packages \> data \> src \> index.ts**.

2.  Replace the whole file with the following code and save it:

    ``` tsx
    //----------------------------------------------------------------------
    // <copyright company="Microsoft Corporation">
    //   Copyright (c) Microsoft Corporation. All rights reserved.
    //   Licensed under the MIT license.
    // </copyright>
    //----------------------------------------------------------------------

    /**
     * The app's Rayfin data schema registration.
     */
    import { Todo } from './Todo.js';

    export type { UniversalAppSchema } from '@rayfin-app/shared';
    export { Todo };

    export const schema = [Todo];
    ```

    ![](./media/image40.png){width="5.833333333333333in" height="2.8778674540682414in"}

**Note:** Keep the **.js** extension in **./Todo.js**, even though the file is named **Todo.ts**. The project uses ES modules and needs it.

### Task 4: Add the record contract to the shared package

1.  Expand **packages \> shared \> src** and open **index.ts**. Check that the breadcrumb shows **packages \> shared \> src \> index.ts**.

2.  Replace the whole file with the following code and save it:

    ``` tsx
    /**
     * Entity map shared by the data registration package and typed browser client.
     *
     * Every entity registered in `packages/data/src/index.ts` (the `schema` array)
     * must have a matching record contract here, so the frontend client
     * (`(await getRayfinClient()).data.Todo`) is fully typed.
     */

    /**
     * Record contract for the Todo entity.
     * Keep these fields in step with `packages/data/src/Todo.ts`.
     */
    export interface TodoRecord {
      id: string;
      title: string;
      notes?: string;
      done: boolean;
      createdAt: Date;
      owner_id: string;
    }

    /**
     * Map of entity name -> record type used by the Rayfin client.
     */
    export type UniversalAppSchema = {
      Todo: TodoRecord;
    };
    ```

    ![](./media/image41.png){width="5.833333333333333in" height="2.9840135608048994in"}

3.  Select **File \> Save All**. No editor tab should show a white dot (an unsaved change).

### Task 5: Build the packages

1.  Run the following commands:

    +++npm run build -w \@rayfin-app/shared+++

    +++npm run build -w \@rayfin-app/data+++

    ![](./media/image42.png){width="5.833333333333333in" height="2.043597987751531in"}

2.  Verify that both commands finish with **tsc -b** and no errors. A **dist** folder appears in each package.

    ![](./media/image43.png){width="5.833333333333333in" height="2.1875in"}

### Task 6: Deploy the Todo table to Fabric

1.  Preview the deployment:

    +++npx rayfin up --dry-run+++

    ![](./media/image44.png){width="5.833333333333333in" height="4.025524934383202in"}

2.  Verify that the planned operations include **POST runtime settings (auth=true, data=true)** and **Generate and apply DAB configuration**.

3.  Deploy:

    +++npx rayfin up+++

4.  Confirm the deployment:

    +++npx rayfin up status+++

**Note:** DAB is Data API builder. Rayfin uses it to generate the data API for your entities.

## Exercise 7: Build the to-do screen

In this exercise, you replace the starter Welcome page with a task tracker that lists, adds, completes, and deletes to-do items. The new component keeps the name **Welcome**, so the rest of the app (**App.tsx**, **Root.tsx**) works without changes.

### Task 1: Back up the starter page

1.  In the terminal, run:

    +++Copy-Item packages\\frontend\\src\\Welcome.tsx packages\\frontend\\Welcome.backup.tsx+++

    ![](./media/image45.png){width="5.833333333333333in" height="3.2402734033245846in"}

### Task 2: Replace Welcome.tsx

1.  Open **packages \> frontend \> src \> Welcome.tsx**.

2.  Select everything (**Ctrl + A**), paste the following code, and save the file:

    ``` tsx
    import { useEffect, useState } from 'react';
    import { getRayfinClient } from './lib/rayfin-client';
    import { useAuth } from './hooks/auth.context';

    type Todo = {
      id: string;
      title: string;
      notes?: string;
      done: boolean;
      createdAt: string | Date;
      owner_id: string;
    };

    /** Reads the signed-in user's id from the session. */
    function getUserId(session: any): string | undefined {
      return (
        session?.user?.id ??
        session?.user?.sub ??
        session?.claims?.sub ??
        session?.sub ??
        session?.userId
      );
    }

    function toList(result: any): Todo[] {
      if (Array.isArray(result)) return result;
      return result?.items ?? result?.data ?? [];
    }

    export function Welcome() {
      const { session } = useAuth() as any;
      const userId = getUserId(session);

      const [todos, setTodos] = useState<Todo[]>([]);
      const [title, setTitle] = useState('');
      const [loading, setLoading] = useState(true);
      const [error, setError] = useState<string | null>(null);

      async function loadTodos() {
        try {
          setLoading(true);
          setError(null);
          const client: any = await getRayfinClient();
          const result = await client.data.Todo
            .select(['id', 'title', 'notes', 'done', 'createdAt', 'owner_id'])
            .orderBy({ createdAt: 'desc' })
            .execute();
          setTodos(toList(result));
        } catch (e: any) {
          console.error('Load failed', e);
          setError(e?.message ?? 'Could not load to-do items.');
        } finally {
          setLoading(false);
        }
      }

      useEffect(() => {
        loadTodos();
      }, []);

      async function addTodo(e: React.FormEvent) {
        e.preventDefault();
        const text = title.trim();
        if (!text) return;
        if (!userId) {
          console.log('Session object:', session);
          setError('Signed-in user id not found. Open F12 > Console and check the "Session object".');
          return;
        }
        try {
          const client: any = await getRayfinClient();
          await client.data.Todo.create({
            title: text,
            done: false,
            createdAt: new Date(),
            owner_id: userId,
          });
          setTitle('');
          await loadTodos();
        } catch (e: any) {
          console.error('Create failed', e);
          setError(e?.message ?? 'Could not add the item.');
        }
      }

      async function toggleDone(todo: Todo) {
        try {
          const client: any = await getRayfinClient();
          await client.data.Todo.update({ id: todo.id }, { done: !todo.done });
          await loadTodos();
        } catch (e: any) {
          console.error('Update failed', e);
          setError(e?.message ?? 'Could not update the item.');
        }
      }

      async function deleteTodo(todo: Todo) {
        try {
          const client: any = await getRayfinClient();
          await client.data.Todo.delete({ id: todo.id });
          await loadTodos();
        } catch (e: any) {
          console.error('Delete failed', e);
          setError(e?.message ?? 'Could not delete the item.');
        }
      }

      const remaining = todos.filter((t) => !t.done).length;

      return (
        <main style={styles.page}>
          <section style={styles.card}>
            <h1 style={styles.h1}>Zava Training Team Tracker</h1>
            <p style={styles.sub}>
              Zava Training Team &middot; {remaining} of {todos.length} open
            </p>

            <form onSubmit={addTodo} style={styles.form}>
              <input
                value={title}
                onChange={(e) => setTitle(e.target.value)}
                placeholder="What needs to be done?"
                maxLength={200}
                style={styles.input}
              />
              <button type="submit" style={styles.addBtn}>Add</button>
            </form>

            {error && <div style={styles.error}>{error}</div>}

            {loading ? (
              <p style={styles.muted}>Loading...</p>
            ) : todos.length === 0 ? (
              <p style={styles.muted}>No items yet. Add your first task above.</p>
            ) : (
              <ul style={styles.list}>
                {todos.map((t) => (
                  <li key={t.id} style={styles.item}>
                    <label style={styles.label}>
                      <input type="checkbox" checked={t.done} onChange={() => toggleDone(t)} />
                      <span style={t.done ? styles.doneText : undefined}>{t.title}</span>
                    </label>
                    <button onClick={() => deleteTodo(t)} style={styles.delBtn}>Delete</button>
                  </li>
                ))}
              </ul>
            )}
          </section>
        </main>
      );
    }

    export default Welcome;

    const styles: Record<string, React.CSSProperties> = {
      page: { minHeight: '100vh', display: 'flex', justifyContent: 'center', padding: '48px 16px', background: '#f5f7fa', fontFamily: 'Segoe UI, sans-serif' },
      card: { width: '100%', maxWidth: 560, background: '#fff', borderRadius: 12, padding: 28, boxShadow: '0 2px 12px rgba(0,0,0,0.08)', height: 'fit-content' },
      h1: { margin: 0, fontSize: 26, color: '#0b5394' },
      sub: { marginTop: 6, color: '#666' },
      form: { display: 'flex', gap: 8, margin: '20px 0' },
      input: { flex: 1, padding: '10px 12px', fontSize: 15, border: '1px solid #ccc', borderRadius: 8 },
      addBtn: { padding: '10px 18px', background: '#0b5394', color: '#fff', border: 'none', borderRadius: 8, cursor: 'pointer' },
      error: { background: '#fdecea', color: '#a00', padding: 10, borderRadius: 8, marginBottom: 12 },
      muted: { color: '#888' },
      list: { listStyle: 'none', padding: 0, margin: 0 },
      item: { display: 'flex', justifyContent: 'space-between', alignItems: 'center', padding: '10px 4px', borderBottom: '1px solid #eee' },
      label: { display: 'flex', gap: 10, alignItems: 'center', cursor: 'pointer' },
      doneText: { textDecoration: 'line-through', color: '#999' },
      delBtn: { background: 'transparent', border: '1px solid #ddd', borderRadius: 6, padding: '4px 10px', cursor: 'pointer', color: '#a00' },
    };
    ```

    ![](./media/image46.png){width="5.833333333333333in" height="3.0210159667541556in"}

3.  Review how the code works:

| **Code**                                | **Purpose**                                                                                                  |
|:----------------------------------------|:-------------------------------------------------------------------------------------------------------------|
| getRayfinClient()                       | Returns the typed Rayfin client. **client.data.Todo** is your table.                                         |
| useAuth()                               | Provides the signed-in session. The user ID is saved in **owner_id**, so the access policy allows the write. |
| .select(\[...\]).orderBy(...).execute() | Reads the user's tasks, newest first                                                                         |
| .create({...})                          | Adds a task                                                                                                  |
| .update({ id }, { done })               | Marks a task as done or not done                                                                             |
| .delete({ id })                         | Deletes a task                                                                                               |

**Tip:** If **useAuth** is underlined in red, find where the hook is exported by running +++Select-String -Path packages\\frontend\\src\\hooks\*.ts, packages\\frontend\\src\\hooks\*.tsx -Pattern "\^export"+++. Then change line 3 to import it from that file, for example **./hooks/use-auth**.

### Task 3: Test the app locally

1.  Run +++npm run dev+++ and open **http://localhost:5173**.

    ![](./media/image47.png){width="5.833333333333333in" height="2.6705785214348206in"}

2.  Verify that the page shows **Zava Training Team Tracker** with the message **No items yet. Add your first task above.** If no red error box appears, the app is connected to the Todo table.

    ![](./media/image48.png){width="5.833333333333333in" height="2.3269794400699912in"}

3.  Enter +++Complete Fabric Apps lab setup+++ and select **Add**.

    ![](./media/image49.png){width="5.833333333333333in" height="2.678160542432196in"}

4.  Add +++Review Rayfin project structure+++.

    ![](./media/image50.png){width="5.833333333333333in" height="2.548924978127734in"}

5.  Select the check box next to **Complete Fabric Apps lab setup**.

    ![](./media/image51.png){width="5.833333333333333in" height="2.69419072615923in"}

6.  Verify that the task is crossed out and the counter shows **1 of 2 open**.

    ![](./media/image52.png){width="5.833333333333333in" height="3.6073764216972877in"}

7.  Press **F5** to reload the page. The tasks are still there, because they are stored in Fabric.

8.  In the terminal, press **Ctrl + C** to stop the server.

## Exercise 8: Add file attachments with Rayfin Storage

The Zava team wants to attach checklists and screenshots to each task. Files don't belong in database rows, so you use **Rayfin Storage**: a managed file folder in OneLake that belongs to your app. You declare the folder as a TypeScript class with the **\@blob** decorator, protect it with an access rule (each user sees only their own files), deploy it with **npx rayfin up**, and then use **client.storage** in the frontend.

| **Data (Exercise 6)**                        | **Storage (this exercise)**                                     |
|:---------------------------------------------|:----------------------------------------------------------------|
| **\@entity()** class becomes a SQL table     | **\@blob()** class becomes a file folder in OneLake             |
| Registered in **packages/data/src/index.ts** | Registered in **packages/storage/rayfin/storage/schema.ts**     |
| Typed by **UniversalAppSchema**              | Typed by **AppStorageSchema**                                   |
| Used through **client.data.Todo**            | Used through **client.storage.Attachment**                      |
| **\@role** policy on **owner_id**            | **\@role** policy on **owner_id** (set by the server on upload) |

**Note:** Storage needs the data service, which you enabled in Exercise 6. It also needs the Fabric tenant setting **Users can access data stored in OneLake with apps external to Fabric**, which is on by default.

### Task 1: Initialize storage

1.  Make sure the development server is stopped. In the terminal, run:

    +++npx rayfin storage init+++

    ![](./media/image53.png){width="6.5in" height="4.134027777777778in"}

2.  Wait for the command to finish. It doesn't deploy anything. It makes these changes in your project:

| **Change**                                                           | **Where**                                                           |
|:---------------------------------------------------------------------|:--------------------------------------------------------------------|
| Turns on the storage service                                         | **rayfin/rayfin.yml**                                               |
| Adds the **\@microsoft/rayfin-storage** client package               | **packages/frontend/package.json**                                  |
| Creates a storage package with a starter folder named **Attachment** | **packages/storage/rayfin/storage/Attachment.ts** and **schema.ts** |
| Adds the browser-side folder map                                     | **packages/frontend/src/lib/storage-schema.ts**                     |
| Adds storage to the app client                                       | **packages/frontend/src/lib/rayfin-client.ts**                      |
| Adds the storage package to the build scripts                        | **package.json** (project root)                                     |

3.  Install the new package links:

    +++npm install+++

    ![](./media/image54.png){width="6.5in" height="4.790277777777778in"}

**Important:** If the output says that it **kept a customized rayfin-client.ts**, storage was **not** added to the client. This happens only if you changed that file. Restore it from the template (or ask your instructor), and then run **npx rayfin storage init** again.

### Task 2: Review the storage configuration

1.  Open **rayfin \> rayfin.yml**. Verify that the **storage** block now looks like this:

    ``` yaml
      storage:
        enabled: true
        path: packages/storage
    ```

    ![](./media/image55.png){width="6.5in" height="3.3784722222222223in"}

2.  In the **Explorer**, expand **packages \> storage \> rayfin \> storage** and open **Attachment.ts**. Review the folder declaration. Don't change it.

    ``` tsx
    import { blob, mb, role, StorageObject } from '@microsoft/rayfin-core';

    @blob({ maxSize: mb(10) })
    @role('authenticated', '*', {
      policy: (claims, item) => claims.sub.eq(item.owner_id),
    })
    export class Attachment extends StorageObject {}
    ```

    ![](./media/image56.png){width="6.5in" height="3.265972222222222in"}

| **Part**                                  | **Meaning**                                                                                                                                             |
|:------------------------------------------|:--------------------------------------------------------------------------------------------------------------------------------------------------------|
| \@blob({ maxSize: mb(10) })               | Turns the class into a storage folder named **Attachment**. Each file can be up to 10 MB.                                                               |
| \@role('authenticated', '\*', { policy }) | Only signed-in users can use the folder, and only for files whose **owner_id** matches their user ID. Without a rule, the server refuses every request. |
| extends StorageObject                     | Gives the class the fields that the server manages for each file, such as **owner_id**, **path**, and **size**. You don't set **owner_id** yourself.    |
| onConflict (not set)                      | The default is **error**: uploading a file to a path that already exists is refused instead of overwriting it.                                          |

3.  Open **schema.ts** in the same folder. It registers the folder: **export const schema = \[Attachment\];**. Only registered folders are deployed.

4.  Open **packages \> frontend \> src \> lib \> storage-schema.ts**. It contains **Attachment: object**, which makes **client.storage.Attachment** typed in the frontend.

5.  Open **packages \> frontend \> src \> lib \> rayfin-client.ts** and find the **services** block. Verify that it now contains **storage: storageService\<AppStorageSchema\>()** next to **data: dataService\<UniversalAppSchema\>()**.

    ![](./media/image57.png){width="6.5in" height="3.6055555555555556in"}

### Task 3: Build and deploy the storage folder

1.  Build the storage package to check the folder declaration:

    +++npm run build -w \@rayfin-app/storage+++

    ![](./media/image58.png){width="6.5in" height="2.879166666666667in"}

2.  Verify that the command finishes without errors.

3.  Preview the deployment:

    +++npx rayfin up --dry-run+++

    ![](./media/image59.png){width="6.5in" height="5.0777777777777775in"}

4.  Verify that the planned operations include **POST runtime settings (auth=true, data=true, storage=true)** and **Generate and apply storage configuration**.

5.  Deploy, and verify that the **Component results** show **storage: success**:

    +++npx rayfin up+++

    ![](./media/image60.png){width="6.5in" height="3.80625in"}

6.  Check the storage configuration explicitly:

    +++npx rayfin up storage apply+++

7.  Verify that the output shows **Generated 1 storage folders**, **Storage configuration applied successfully!**, and the warning **No changes detected; configuration is already up to date.** This confirms that the **Attachment** folder is already deployed.

    ![](./media/image61.png){width="6.5in" height="3.9347222222222222in"}

**Important:** If the output says that the **storage endpoint was not found**, Rayfin Storage isn't available in your Fabric environment yet. Tell your instructor, skip to Exercise 9, and continue without attachments.

### Task 4: Create the Attachments component

1.  In the **Explorer**, right-click **packages \> frontend \> src**, select **New File...**, and name the file +++Attachments.tsx+++.

    ![](./media/image62.png){width="5.109620516185477in" height="4.838067585301837in"}

    ![](./media/image63.png){width="5.548896544181977in" height="5.611399825021873in"}

2.  Paste the following code and save the file:

    ``` tsx
    import { useEffect, useRef, useState } from 'react';
    import { getRayfinClient } from './lib/rayfin-client';

    type StoredFile = { path: string; name: string; size: number; status?: string };

    function formatSize(bytes: number) {
      if (bytes < 1024) return `${bytes} B`;
      if (bytes < 1024 * 1024) return `${(bytes / 1024).toFixed(1)} KB`;
      return `${(bytes / (1024 * 1024)).toFixed(1)} MB`;
    }

    /** Lists, uploads, downloads, and deletes the files attached to one task. */
    export function Attachments({ todoId }: { todoId: string }) {
      const [files, setFiles] = useState<StoredFile[]>([]);
      const [busy, setBusy] = useState(false);
      const [error, setError] = useState<string | null>(null);
      const picker = useRef<HTMLInputElement>(null);

      async function loadFiles() {
        try {
          const client: any = await getRayfinClient();
          const result = await client.storage.Attachment.list(todoId, { limit: 20 });
          setFiles(result.items ?? []);
        } catch (e: any) {
          console.error('List failed', e);
          setError(e?.message ?? 'Could not load the attachments.');
        }
      }

      useEffect(() => {
        loadFiles();
      }, [todoId]);

      async function uploadFile(e: React.ChangeEvent<HTMLInputElement>) {
        const file = e.target.files?.[0];
        e.target.value = '';
        if (!file) return;
        if (file.size > 10 * 1024 * 1024) {
          setError('Files must be 10 MB or smaller.');
          return;
        }
        try {
          setBusy(true);
          setError(null);
          const client: any = await getRayfinClient();
          await client.storage.Attachment.upload(`${todoId}/${file.name}`, file);
          await loadFiles();
        } catch (e: any) {
          console.error('Upload failed', e);
          setError(
            e?.code === 'Conflict'
              ? 'A file with this name is already attached to this task.'
              : e?.message ?? 'Could not upload the file.'
          );
        } finally {
          setBusy(false);
        }
      }

      async function downloadFile(f: StoredFile) {
        try {
          const client: any = await getRayfinClient();
          const result = await client.storage.Attachment.download(f.path);
          const blob = await new Response(result.stream, {
            headers: result.contentType ? { 'Content-Type': result.contentType } : undefined,
          }).blob();
          const url = URL.createObjectURL(blob);
          const link = document.createElement('a');
          link.href = url;
          link.download = f.name;
          link.click();
          setTimeout(() => URL.revokeObjectURL(url), 1000);
        } catch (e: any) {
          console.error('Download failed', e);
          setError(e?.message ?? 'Could not download the file.');
        }
      }

      async function removeFile(f: StoredFile) {
        try {
          setBusy(true);
          setError(null);
          const client: any = await getRayfinClient();
          await client.storage.Attachment.delete(f.path);
          await loadFiles();
        } catch (e: any) {
          console.error('Delete failed', e);
          setError(e?.message ?? 'Could not delete the file.');
        } finally {
          setBusy(false);
        }
      }

      return (
        <div style={styles.box}>
          {files.map((f) => (
            <div key={f.path} style={styles.file}>
              <button
                onClick={() => downloadFile(f)}
                disabled={f.status === 'Deleting'}
                style={styles.link}
              >
                {f.name}
              </button>
              <span style={styles.size}>{formatSize(f.size)}</span>
              <button onClick={() => removeFile(f)} disabled={busy} style={styles.remove}>
                Remove
              </button>
            </div>
          ))}
          <input ref={picker} type="file" onChange={uploadFile} style={{ display: 'none' }} />
          <button onClick={() => picker.current?.click()} disabled={busy} style={styles.attach}>
            {busy ? 'Working...' : 'Attach file'}
          </button>
          {error && <div style={styles.error}>{error}</div>}
        </div>
      );
    }

    const styles: Record<string, React.CSSProperties> = {
      box: { margin: '6px 0 4px 26px' },
      file: { display: 'flex', alignItems: 'center', gap: 8, fontSize: 13, padding: '2px 0' },
      link: { background: 'none', border: 'none', padding: 0, color: '#0b5394', textDecoration: 'underline', cursor: 'pointer' },
      size: { color: '#888' },
      remove: { background: 'transparent', border: 'none', color: '#a00', cursor: 'pointer', fontSize: 12 },
      attach: { marginTop: 4, background: 'transparent', border: '1px dashed #0b5394', borderRadius: 6, padding: '2px 10px', color: '#0b5394', cursor: 'pointer', fontSize: 12 },
      error: { background: '#fdecea', color: '#a00', padding: 6, borderRadius: 6, marginTop: 6, fontSize: 12 },
    };
    ```

    ![](./media/image64.png){width="6.5in" height="3.4375in"}

3.  Review how the code works:

| **Code**                                      | **Purpose**                                                                                         |
|:----------------------------------------------|:----------------------------------------------------------------------------------------------------|
| client.storage.Attachment                     | The **Attachment** folder, typed by **AppStorageSchema**                                            |
| .upload(\`\${todoId}/\${file.name}\`, file)   | Uploads the file under a sub-folder named after the task ID, so each task has its own files         |
| .list(todoId, { limit: 20 })                  | Lists the files under that task. Returns **{ items, continuation }**.                               |
| .download(path) + new Response(stream).blob() | Downloads the file as a stream and saves it in the browser                                          |
| .delete(path)                                 | Deletes the file and waits until the deletion is complete                                           |
| e.code === 'Conflict'                         | The folder refuses a second upload with the same name, because **onConflict** defaults to **error** |

**Note:** The task ID in the path only organizes the files. Security comes from the folder's **\@role** policy: even if someone guesses another user's path, the server refuses the request.

### Task 5: Show attachments on each task

In this task, you make three small changes to **Welcome.tsx**.

1.  Open **packages \> frontend \> src \> Welcome.tsx**.

2.  Below the existing **import** lines at the top of the file, add this line:

    ``` tsx
    import { Attachments } from './Attachments';
    ```

3.  Find the **\<li key={t.id} style={styles.item}\>** block inside **todos.map(...)**. Replace the whole **\<li\> ... \</li\>** block with the following code. It wraps the existing row in a **\<div\>** and adds **\<Attachments\>** under it:

    ``` tsx
                  <li key={t.id} style={{ borderBottom: '1px solid #eee', padding: '4px 0' }}>
                    <div style={{ ...styles.item, borderBottom: 'none' }}>
                      <label style={styles.label}>
                        <input type="checkbox" checked={t.done} onChange={() => toggleDone(t)} />
                        <span style={t.done ? styles.doneText : undefined}>{t.title}</span>
                      </label>
                      <button onClick={() => deleteTodo(t)} style={styles.delBtn}>Delete</button>
                    </div>
                    <Attachments todoId={t.id} />
                  </li>
    ```

4.  Find the **deleteTodo** function. Directly above the line **await client.data.Todo.delete({ id: todo.id });**, add these lines, so that a task's files are deleted together with the task:

    ``` tsx
          const attached = await client.storage.Attachment.list(todo.id);
          for (const f of attached.items ?? []) {
            await client.storage.Attachment.delete(f.path);
          }

    Verify the code
    import { useEffect, useState } from 'react';
    import { getRayfinClient } from './lib/rayfin-client';
    import { useAuth } from './hooks/auth.context';
    import { Attachments } from './Attachments';

    type Todo = {
      id: string;
      title: string;
      notes?: string;
      done: boolean;
      createdAt: string | Date;
      owner_id: string;
    };

    /** Reads the signed-in user's id from the session. */
    function getUserId(session: any): string | undefined {
      return (
        session?.user?.id ??
        session?.user?.sub ??
        session?.claims?.sub ??
        session?.sub ??
        session?.userId
      );
    }

    function toList(result: any): Todo[] {
      if (Array.isArray(result)) return result;
      return result?.items ?? result?.data ?? [];
    }

    export function Welcome() {
      const { session } = useAuth() as any;
      const userId = getUserId(session);

      const [todos, setTodos] = useState<Todo[]>([]);
      const [title, setTitle] = useState('');
      const [loading, setLoading] = useState(true);
      const [error, setError] = useState<string | null>(null);

      async function loadTodos() {
        try {
          setLoading(true);
          setError(null);
          const client: any = await getRayfinClient();
          const result = await client.data.Todo
            .select(['id', 'title', 'notes', 'done', 'createdAt', 'owner_id'])
            .orderBy({ createdAt: 'desc' })
            .execute();
          setTodos(toList(result));
        } catch (e: any) {
          console.error('Load failed', e);
          setError(e?.message ?? 'Could not load to-do items.');
        } finally {
          setLoading(false);
        }
      }

      useEffect(() => {
        loadTodos();
      }, []);

      async function addTodo(e: React.FormEvent) {
        e.preventDefault();
        const text = title.trim();
        if (!text) return;

        if (!userId) {
          console.log('Session object:', session);
          setError('Signed-in user id not found. Open F12 > Console and check the "Session object".');
          return;
        }

        try {
          const client: any = await getRayfinClient();
          await client.data.Todo.create({
            title: text,
            done: false,
            createdAt: new Date(),
            owner_id: userId,
          });
          setTitle('');
          await loadTodos();
        } catch (e: any) {
          console.error('Create failed', e);
          setError(e?.message ?? 'Could not add the item.');
        }
      }

      async function toggleDone(todo: Todo) {
        try {
          const client: any = await getRayfinClient();
          await client.data.Todo.update({ id: todo.id }, { done: !todo.done });
          await loadTodos();
        } catch (e: any) {
          console.error('Update failed', e);
          setError(e?.message ?? 'Could not update the item.');
        }
      }

      async function deleteTodo(todo: Todo) {
        try {
          const client: any = await getRayfinClient();
          // Delete the task's attached files first, then the task itself
          const attached = await client.storage.Attachment.list(todo.id);
          for (const f of attached.items ?? []) {
            await client.storage.Attachment.delete(f.path);
          }
          await client.data.Todo.delete({ id: todo.id });
          await loadTodos();
        } catch (e: any) {
          console.error('Delete failed', e);
          setError(e?.message ?? 'Could not delete the item.');
        }
      }

      const remaining = todos.filter((t) => !t.done).length;

      return (
        <main style={styles.page}>
          <section style={styles.card}>
            <h1 style={styles.h1}>Zava Training Team Tracker</h1>
            <p style={styles.sub}>
              Zava Training Team &middot; {remaining} of {todos.length} open
            </p>

            <form onSubmit={addTodo} style={styles.form}>
              <input
                value={title}
                onChange={(e) => setTitle(e.target.value)}
                placeholder="What needs to be done?"
                maxLength={200}
                style={styles.input}
              />
              <button type="submit" style={styles.addBtn}>Add</button>
            </form>

            {error && <div style={styles.error}>{error}</div>}

            {loading ? (
              <p style={styles.muted}>Loading...</p>
            ) : todos.length === 0 ? (
              <p style={styles.muted}>No items yet. Add your first task above.</p>
            ) : (
              <ul style={styles.list}>
                {todos.map((t) => (
                  <li key={t.id} style={{ borderBottom: '1px solid #eee', padding: '4px 0' }}>
                    <div style={{ ...styles.item, borderBottom: 'none' }}>
                      <label style={styles.label}>
                        <input type="checkbox" checked={t.done} onChange={() => toggleDone(t)} />
                        <span style={t.done ? styles.doneText : undefined}>{t.title}</span>
                      </label>
                      <button onClick={() => deleteTodo(t)} style={styles.delBtn}>Delete</button>
                    </div>
                    <Attachments todoId={t.id} />
                  </li>
                ))}
              </ul>
            )}
          </section>
        </main>
      );
    }

    export default Welcome;

    const styles: Record<string, React.CSSProperties> = {
      page: { minHeight: '100vh', display: 'flex', justifyContent: 'center', padding: '48px 16px', background: '#f5f7fa', fontFamily: 'Segoe UI, sans-serif' },
      card: { width: '100%', maxWidth: 560, background: '#fff', borderRadius: 12, padding: 28, boxShadow: '0 2px 12px rgba(0,0,0,0.08)', height: 'fit-content' },
      h1: { margin: 0, fontSize: 26, color: '#0b5394' },
      sub: { marginTop: 6, color: '#666' },
      form: { display: 'flex', gap: 8, margin: '20px 0' },
      input: { flex: 1, padding: '10px 12px', fontSize: 15, border: '1px solid #ccc', borderRadius: 8 },
      addBtn: { padding: '10px 18px', background: '#0b5394', color: '#fff', border: 'none', borderRadius: 8, cursor: 'pointer' },
      error: { background: '#fdecea', color: '#a00', padding: 10, borderRadius: 8, marginBottom: 12 },
      muted: { color: '#888' },
      list: { listStyle: 'none', padding: 0, margin: 0 },
      item: { display: 'flex', justifyContent: 'space-between', alignItems: 'center', padding: '10px 4px', borderBottom: '1px solid #eee' },
      label: { display: 'flex', gap: 10, alignItems: 'center', cursor: 'pointer' },
      doneText: { textDecoration: 'line-through', color: '#999' },
      delBtn: { background: 'transparent', border: '1px solid #ddd', borderRadius: 6, padding: '4px 10px', cursor: 'pointer', color: '#a00' },
    };
    ```

5.  Select **File \> Save All**.

### Task 6: Test attachments locally

1.  Create a sample file to attach:

    +++Set-Content -Path C:\\LabFiles\\FabricApps\\zava-lab-checklist.txt -Value "Zava lab checklist: environment ready, project reviewed"+++

    ![](./media/image67.png){width="6.5in" height="1.8659722222222221in"}

2.  Run +++npm run dev+++ and open **http://localhost:5173**. Sign in if prompted.

    ![](./media/image68.png){width="6.5in" height="4.344444444444444in"}

3.  Verify that each task now shows an **Attach file** button under its title.

    ![](./media/image69.png){width="6.5in" height="3.388888888888889in"}

4.  Under **Review Rayfin project structure**, select **Attach file**. In the **Open** dialog, go to **C:\\LabFiles\\FabricApps**, select **zava-lab-checklist.txt**, and select **Open**.

    ![](./media/image70.png){width="6.5in" height="3.388888888888889in"}

    ![](./media/image71.png){width="6.5in" height="4.231944444444444in"}

5.  Wait a few seconds while the button shows **Working...**. Verify that **zava-lab-checklist.txt** appears under the task with its size.

    ![](./media/image72.png){width="6.5in" height="4.759027777777778in"}

6.  Select **zava-lab-checklist.txt**. The browser downloads the file. Open it and verify its text.

    ![](./media/image73.png){width="6.5in" height="4.75in"}

7.  Select **Attach file** under the same task again and select the same file. Verify that the upload is refused with the message **A file with this name is already attached to this task.**, because the folder doesn't overwrite files.

8.  Press **F5** to reload the page. The attachment is still there, because it is stored in OneLake.

9.  In the terminal, press **Ctrl + C** to stop the server.

**Note:** Storage has no local emulator. When you run **npm run dev**, the page runs on your computer, but the files are read from and written to your app in Fabric. If the local page shows a storage error, run +++npx rayfin dev storage apply+++, start **npm run dev** again, and retry. If it still fails, continue with Exercise 9 and test attachments on the hosted URL.

## Exercise 9: Publish and verify in Fabric

### Task 1: Publish the app

1.  Publish the frontend and the backend:

    +++npx rayfin up+++

2.  Verify that the output ends with **Your app is live at: https://\<your-app\>.webapp.fabricapps.net**.

    ![](./media/image74.png){width="6.5in" height="3.834722222222222in"}

3.  Open the hosting URL in the browser and sign in with your lab account if prompted. Verify that **Zava Training Team Tracker** appears and that the tasks you created locally are listed.

    ![](./media/image75.png){width="5.833333333333333in" height="3.0656627296587926in"}

    ![](./media/image76.png){width="6.5in" height="3.5555555555555554in"}

**Note:** The local app and the hosted app use the same Fabric backend, so they show the same data and the same attachments.

4.  Verify that **zava-lab-checklist.txt** appears under **Review Rayfin project structure**. Select it to download it from the hosted app.

5.  Add +++Publish app to Fabric workspace+++ and select **Add**. The counter shows **2 of 3 open**.

    ![](./media/image77.png){width="6.5in" height="4.401388888888889in"}

    ![](./media/image78.png){width="5.833333333333333in" height="3.978435039370079in"}

### Task 2: Verify the app in the Fabric portal

1.  In the Fabric portal, open your workspace **Rayfin-Fabric-Todoapp@lab.LabInstance.Id**. Notice the **to-do-app** App item and its **SQL database** and **SQL analytics endpoint**, which were created by **npx rayfin up**. Select **to-do-app**.

    ![](./media/image79.png){width="5.833333333333333in" height="2.5673753280839895in"}

**Note:** The workspace also contains the **To do_App** item that you created in the portal in Exercise 2. The CLI deploys the project to its own item, **to-do-app**.

2.  The app opens inside Fabric with your tasks.

    ![](./media/image80.png){width="6.5in" height="3.1194444444444445in"}

3.  Select the check box next to **Review Rayfin project structure**.

    ![](./media/image81.png){width="6.5in" height="3.7625in"}

4.  Select **Delete** next to **Complete Fabric Apps lab setup**.

    ![](./media/image82.png){width="6.5in" height="3.7625in"}

5.  Enter +++Explore the app+++ and select **Add**.

    ![](./media/image83.png){width="5.09053915135608in" height="4.5418996062992125in"}

6.  Verify the result: three tasks, with the counter showing **2 of 3 open**.

    ![](./media/image84.png){width="5.333607830271216in" height="5.000256999125109in"}

7.  At the top right of the app, select **Manage app** to open the app's management view.

    ![](./media/image85.png){width="6.5in" height="2.2645833333333334in"}

8.  Select **Metrics** in the left menu, and review the **App** metrics for the **Last 24 hours**, such as **Sign ins count** and **App loads**.

    ![](./media/image86.png){width="6.5in" height="2.6680555555555556in"}

9.  Select **Storage** in the left menu. Verify that **Files** contains the **attachment** folder.

    ![](./media/image87.png){width="6.5in" height="2.5in"}

10. Expand **Files \> attachment**, and select the sub-folder named after the task ID. Verify that it contains **zava-lab-checklist.txt** (57 B).

    ![](./media/image88.png){width="6.5in" height="2.1034722222222224in"}

**Useful deploy commands**

| **Command**                    | **Purpose**                                                                               |
|:-------------------------------|:------------------------------------------------------------------------------------------|
| npx rayfin up                  | Deploy everything: settings, database, storage folders, and frontend                      |
| npx rayfin up --dry-run        | Preview the changes without applying them                                                 |
| npx rayfin up db apply         | Apply schema changes only                                                                 |
| npx rayfin up staticapp deploy | Deploy the frontend only                                                                  |
| npx rayfin storage init        | Add storage to the project: service, package, starter folder, and client (doesn't deploy) |
| npx rayfin up storage apply    | Apply or retry storage folder changes only                                                |
| npx rayfin up status           | Show the deployment state                                                                 |
| npx rayfin login               | Sign in again (fixes 401 and 403 errors)                                                  |

## Troubleshooting

| **Symptom**                                                    | **Cause and fix**                                                                                                                                       |
|:-----------------------------------------------------------------|:-----------------------------------------------------------------------------------------------------------------------------------|
| No rayfin/data folder                                          | This template keeps entities in **packages/data/src**. Follow Exercise 6.                                                                               |
| Dialect is required when Data module is enabled                | Add **dialect: mssql** under **services.data** in **rayfin.yml**.                                                                                       |
| Map keys must be unique at line 16 ... data:                   | **data:** is indented under **auth:**. Move it back so it lines up with **auth:** (two spaces in).                                                      |
| Yellow or red underline on import { Todo }                     | You edited the wrong **index.ts**. Check the breadcrumb: the shared contract belongs in **packages/shared/src/index.ts**.                               |
| White dot on an editor tab                                     | The file isn't saved. Select **File \> Save All**.                                                                                                      |
| useAuth underlined in red                                      | Import it from the file that exports it (see the tip in Exercise 7).                                                                                    |
| Signed-in user id not found                                    | Press **F12 \> Console**, look at the logged **Session object**, and update **getUserId()** to use the field that holds the user ID.                    |
| Internal server error after a successful deploy                | A **\@text** field is missing **max**. Add a bound and run **npx rayfin up** again.                                                                     |
| 401 or 403 from the CLI                                        | Run **npx rayfin login**, and then run **npx rayfin up** again.                                                                                         |
| DeprecationWarning or react-swc message                        | Harmless. You can ignore it.                                                                                                                            |
| App item missing from **New item**                             | Ask the administrator to enable **Fabric apps**, and then wait a few minutes.                                                                           |
| EBADENGINE warning during npm install                          | Node.js is earlier than 22.13. Install the current LTS version and reopen VS Code.                                                                      |
| Storage endpoint was not found                                 | Rayfin Storage isn't available in this Fabric environment yet. Tell your instructor and continue without attachments.                                   |
| client.storage is undefined or Attachment is underlined in red | **npx rayfin storage init** kept a customized **rayfin-client.ts**. Restore the template file and run the command again.                                |
| Upload or download fails with a permission error               | Make sure you're signed in. Ask the administrator to check the tenant setting **Users can access data stored in OneLake with apps external to Fabric**. |
| Upload refused for a file you already attached                 | Expected. The folder doesn't overwrite files. Remove the old file first, or rename the new one.                                                         |
| Upload or delete blocked right after a failed attempt          | An interrupted operation can block the same path for a while. Wait a few minutes and retry.                                                             |

## Clean up resources

1.  In the Fabric portal, select the **Rayfin-Fabric-Todoapp@lab.LabInstance.Id** workspace from the navigation pane.

    ![](./media/image89.png){width="5.833333333333333in" height="3.5111909448818897in"}

2.  Select the **...** option next to the workspace name, and then select **Workspace settings**.

    ![](./media/image90.png){width="5.833333333333333in" height="2.5489807524059493in"}

3.  Navigate to the bottom of the **General** tab, select **Remove this workspace**, and then confirm the deletion.

    ![](./media/image91.png){width="5.833333333333333in" height="2.9378608923884513in"}

    ![](./media/image92.png){width="5.833333333333333in" height="1.5970220909886264in"}

    ![](./media/image93.png){width="5.833333333333333in" height="1.7475120297462816in"}

**Note:** Removing the workspace also removes the app's storage folder and every attached file.

4.  If you no longer need the local project, delete the folder **C:\\LabFiles\\FabricApps\\to-do-app** and the file **C:\\LabFiles\\FabricApps\\zava-lab-checklist.txt**.

## Summary

In this lab, you built the **Zava Training Team Tracker** as a Microsoft Fabric app, by hand and without an AI coding agent. You created a workspace and an **App** item, scaffolded a Rayfin project with the CLI, and explored its structure. You deployed the starter app and ran it locally. You then enabled the data service, defined a secured **Todo** entity in which each signed-in user sees only their own rows, registered it in the data and shared packages, and deployed the table to Fabric. You replaced the starter page with a React screen that reads and writes tasks through the typed Rayfin client. You then added Rayfin Storage: a secured **Attachment** folder in OneLake in which each user sees only their own files, and you uploaded, listed, downloaded, and deleted task attachments through the same client. Finally, you published the app to its Fabric hosting URL and verified it in the Fabric portal.
