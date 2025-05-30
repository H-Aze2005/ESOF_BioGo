# _BioGo_ Development Report

Welcome to the documentation pages of _BioGo_!

This Software Development Report, tailored for LEIC-ES-2024-25, provides comprehensive details about _BioGo_, from high-level vision to low-level implementation decisions. It’s organised by the following activities. 

* [Business modeling](#Business-Modelling) 
  * [Product Vision](#Product-Vision)
  * [Features and Assumptions](#Features-and-Assumptions)
  * [Elevator Pitch](#Elevator-pitch)
* [Requirements](#Requirements)
  * [User stories](#User-stories)
  * [Domain model](#Domain-model)
* [Architecture and Design](#Architecture-And-Design)
  * [Logical architecture](#Logical-Architecture)
  * [Physical architecture](#Physical-Architecture)
  * [Vertical prototype](#Vertical-Prototype)
* [Project management](#Project-Management)
  * [Sprint 0](#Sprint-0)
  * [Sprint 1](#Sprint-1)
  * [Sprint 2](#Sprint-2)
  * [Sprint 3](#Sprint-3)
  * [Sprint 4](#Sprint-4)
  * [Final Release](#Final-Release)

Contributions are expected to be made exclusively by the initial team, but we may open them to the community, after the course, in all areas and topics: requirements, technologies, development, experimentation, testing, etc.

Please contact us!

Thank you!

* Carlos Ferreira (up202304252@up.pt)
* Dinis Pinto (up202306480@up.pt)
* Hugo Azevedo (up202305965@up.pt)
* Maria Jesus (up202306762@up.pt)

---
## Business Modelling

Business modeling in software development involves defining the product's vision, understanding market needs, aligning features with user expectations, and setting the groundwork for strategic planning and execution.

### Product Vision

"Empower young minds to explore and protect biodiversity through a gamified mobile experience that makes learning about plants and ecosystems interactive, fun, and impactful."

### Features and Assumptions

#### Initial Features
- **Plant identification -** Plant species identification through submition of photographs.
- **Library of found plants -** Records of found plants species with information regarding the identified species.
- **Map overview -** Map showcasing the location the plants were found, marked by an interactable pin.
- **Gamification -** A leaderboard that leads itself to a gamification of the app, tracking points gained through identifying plant species.

#### Initial Assumptions
  - Users will have access to smartphones with cameras and GPS capabilities.
  - The app will primarily be used in outdoor environments where plant species can be scanned.
  - Players will be motivated by gamification mechanics such as leaderboards.
  - A strong internet connection will be required for real-time processing of images and retrieving educational content.

#### Key Dependencies (APIs Required)
  - PlantNet API - For plant identification and species recognition.
  - Gemini API - For dynamic educational content tailored to users needs.
  - OpenStreetMaps - To display a map and rgeolocate plant identifications.
  - Firebase - To manage user accounts securely and for storing collected plant data and user progress.

### Elevator Pitch

"Discover the world of biodiversity with our educational mobile app BioGO, designed to inspire young minds! Using cutting-edge plant identification technology, users can snap photos to identify plant species and learn about them through an interactive library. Each discovery is pinned to a map, creating a personalized record of their exploration. To make learning even more exciting, the app features a leaderboard that turns every plant identified into points, sparking friendly competition and a sense of achievement. By blending education, exploration, and fun, we empower the next generation to connect with nature, protect ecosystems, and grow into biodiversity champions!"

## Requirements

### User Stories
<!-- 
In this section, you should describe all kinds of requirements for your module: functional and non-functional requirements.

For LEIC-ES-2024-25, the requirements will be gathered and documented as user stories. 

Please add in this section a concise summary of all the user stories.

**User stories as GitHub Project Items**
The user stories themselves should be created and described as items in your GitHub Project with the label "user story". 

A user story is a description of a desired functionality told from the perspective of the user or customer. A starting template for the description of a user story is *As a < user role >, I want < goal > so that < reason >.*

Name the item with either the full user story or a shorter name. In the “comments” field, add relevant notes, mockup images, and acceptance test scenarios, linking to the acceptance test in Gherkin when available, and finally estimate value and effort.

**INVEST in good user stories**. 
You may add more details after, but the shorter and complete, the better. In order to decide if the user story is good, please follow the [INVEST guidelines](https://xp123.com/articles/invest-in-good-stories-and-smart-tasks/).

**User interface mockups**.
After the user story text, you should add a draft of the corresponding user interfaces, a simple mockup or draft, if applicable.

**Acceptance tests**.
For each user story you should write also the acceptance tests (textually in [Gherkin](https://cucumber.io/docs/gherkin/reference/)), i.e., a description of scenarios (situations) that will help to confirm that the system satisfies the requirements addressed by the user story.

**Value and effort**.
At the end, it is good to add a rough indication of the value of the user story to the customers (e.g. [MoSCoW](https://en.wikipedia.org/wiki/MoSCoW_method) method) and the team should add an estimation of the effort to implement it, for example, using points in a kind-of-a Fibonnacci scale (1,2,3,5,8,13,20,40, no idea).

-->

1. **Plant Identification & Record Keeping**  
 "As a user, I want to photograph plants to identify them, as well as being able to store my findings in an organized personal collection, complete with photos, dates, and locations."

2. **Learning About Plant Species**  
 "As a user, I want to learn detailed information about plant species, including their names, descriptions, uses, ecological significance, and conservation status using AI language model."

3. **Interactive Map for Findings**  
 "As a user, I want to view my findings on an interactive map with pins representing locations. When zoomed in, I can see detailed information about the plant, and when zoomed out, I see summary clusters."

4. **Account Creation & Sync**  
 "As a user, I want to create an account to sync my activity across devices, access my personalized collection, and participate in community features like leaderboards."

5. **Gamification & Scorin**  
 "As a user, I want to earn points for discovering unique plant species and rise in the community leaderboard. Points should be based on plant rarity and discovery frequency to reward engagement and exploration."

6. **Profile Customization**  
 "As a user, I want to personalize my profile by updating my picture, username, email, and password, so I feel more connected to my app experience."

#### User Interface Mockup

<p align="center" justify="center">
  <img src="documentation/Mockups.png">
</p>

#### Acceptance Tests


```gherkin
Feature: Plant Identification & Record Keeping
User should be able to photograph plants, identify them, and save findings in a personal collection.

Scenario: User identifies and saves a plant finding
- Given I expect the user opens the plant identification screen
- And I expect the user captures a photo of a plant
- When the user saves the identified plant to their collection
- Then the plant should appear in the user’s personal collection with its details
```

```gherkin
Feature: Learning About Plant Species
User should be able to learn about plants, including their detailed information.

Scenario: User searches for and views plant information
- Given I expect the user opens the plant learning screen
- And I expect the user searches for a specific plant (e.g., "Oak Tree")
- When the user selects a plant from the search results
- Then the detailed information about the plant should be displayed
```

```gherkin
Feature: Interactive Map for Findings
User should be able to view findings on an interactive map.

Scenario: User views their findings on the map
- Given I expect the user navigates to the interactive map screen
- And the map displays pins for all recorded findings
- When the user taps on a map pin
- Then detailed information about the selected plant should appear

```

```gherkin
Feature: Account Creation & Sync
User should be able to create an account and sync their data.

Scenario: User creates an account successfully
- Given I expect the user navigates to the sign-up screen
- And the user provides valid email and password information
- When the user submits the form
- Then the account should be created, and the user should see a welcome screen
```

```gherkin
Feature: Gamification & Scoring
User should earn points for discovering unique plant species and rise in the leaderboard.

Scenario: User earns points for a new discovery
- Given the user identifies a new plant species
- When the plant is saved to their collection
- Then the user’s score should increase based on the plant's rarity

Scenario: User views their leaderboard rank
- Given the user navigates to the leaderboard screen
- When the leaderboard is displayed
- Then the user’s rank and total points should be visible
```

```gherkin
Feature: Profile Customization
User should be able to personalize their profile.

Scenario: User updates profile details
- Given the user navigates to the profile screen
- And the user updates their profile picture, username, or email
- When the user saves the changes
- Then the updated profile information should be displayed
```

#### Value and Effort

#### Must-Have Features:  
**Plant Identification & Record Keeping**
- Value: This is the core functionality of the app, enabling users to identify plants and store their findings. It directly fulfills the primary purpose of the app.
- Effort: Medium to High. Requires integration of a plant identification API, database for record storage, and user interface design (8).

**Interactive Map for Findings**
- Value: Provides users with a visual way to track and revisit their discoveries. Enhances user experience and engagement.
- Effort: High. Requires map integration (e.g., Google Maps or Mapbox), clustering logic, and dynamic data rendering (8).

**Account Creation & Sync**
- Value: Ensures data persistence and cross-device accessibility. Enables personalized experiences and community participation.
- Effort: Medium to High. Requires backend support for account creation, authentication, and data syncing (5).

#### Should-Have Features:
**Learning About Plant Species**
- Value: Adds educational value to the app, making it more engaging for users who want to deepen their knowledge.
- Effort: Medium. Involves querying an AI or database for plant-related information and presenting it in a user-friendly format (8).

**Gamification & Scoring**
- Value: Boosts user retention and motivation by encouraging exploration and competition.
- Effort: Medium. Requires a scoring system, leaderboard logic, and rarity-based calculations.

#### Could-Have Features:
**Profile Customization**
- Value: Allows users to personalize their experience, fostering a stronger emotional connection with the app.
- Effort: Low to Medium. Requires basic UI updates and database adjustments for profile settings.


### Domain model

<!-- 
To better understand the context of the software system, it is useful to have a simple UML class diagram with all and only the key concepts (names, attributes) and relationships involved of the problem domain addressed by your app. 
Also provide a short textual description of each concept (domain class). 

Example:
 <p align="center" justify="center">
  <img src="https://github.com/FEUP-LEIC-ES-2022-23/templates/blob/main/images/DomainModel.png"/>
</p>
-->

<p align="center" justify="center">
  <img src="documentation/ClassUML.png">
</p>

## Architecture and Design
<!--
The architecture of a software system encompasses the set of key decisions about its organization. 

A well written architecture document is brief and reduces the amount of time it takes new programmers to a project to understand the code to feel able to make modifications and enhancements.

To document the architecture requires describing the decomposition of the system in their parts (high-level components) and the key behaviors and collaborations between them. 

In this section you should start by briefly describing the components of the project and their interrelations. You should describe how you solved typical problems you may have encountered, pointing to well-known architectural and design patterns, if applicable.
-->


### Logical architecture
<!--
The purpose of this subsection is to document the high-level logical structure of the code (Logical View), using a UML diagram with logical packages, without the worry of allocating to components, processes or machines.

It can be beneficial to present the system in a horizontal decomposition, defining layers and implementation concepts, such as the user interface, business logic and concepts.

Example of _UML package diagram_ showing a _logical view_ of the Eletronic Ticketing System (to be accompanied by a short description of each package):

![LogicalView](https://user-images.githubusercontent.com/9655877/160585416-b1278ad7-18d7-463c-b8c6-afa4f7ac7639.png)
-->

<p align="center" justify="center">
  <img src="documentation/ArquiteturaLogica.png">
</p>


### Physical architecture
<!--
The goal of this subsection is to document the high-level physical structure of the software system (machines, connections, software components installed, and their dependencies) using UML deployment diagrams (Deployment View) or component diagrams (Implementation View), separate or integrated, showing the physical structure of the system.

It should describe also the technologies considered and justify the selections made. Examples of technologies relevant for ESOF are, for example, frameworks for mobile applications (such as Flutter).

Example of _UML deployment diagram_ showing a _deployment view_ of the Eletronic Ticketing System (please notice that, instead of software components, one should represent their physical/executable manifestations for deployment, called artifacts in UML; the diagram should be accompanied by a short description of each node and artifact):

![DeploymentView](https://user-images.githubusercontent.com/9655877/160592491-20e85af9-0758-4e1e-a704-0db1be3ee65d.png)
-->

<p align="center" justify="center">
  <img src="documentation/ArquiteturaFisica.png">
</p>


### Vertical prototype
<!--
To help on validating all the architectural, design and technological decisions made, we usually implement a vertical prototype, a thin vertical slice of the system integrating as much technologies we can.

In this subsection please describe which feature, or part of it, you have implemented, and how, together with a snapshot of the user interface, if applicable.

At this phase, instead of a complete user story, you can simply implement a small part of a feature that demonstrates thay you can use the technology, for example, show a screen with the app credits (name and authors).
-->

Our vertical prototype includes all core features necessary to demonstrate the full user experience:

 - **Authentication:** Seamless login and signup flows.
 - **Home Page:** Displays all identified plants with individual plant detail pages.
 - **Plant Identification:** Users can identify plants using their phone's camera.
 - **Interactive Map:** Visualizes the geolocation of all species collected by the user.
 - **Rankings:** View all-time and weekly rankings based on user contributions.
 - **Profile Management:** Easily update avatar, username, email, and password from the profile edit page.



<p align="center" justify="center">
  <img src="documentation/home.gif" width="200px">
  <img src="documentation/camera.gif" width="200px">
  <img src="documentation/map.gif" width="200px">
  <img src="documentation/ranking.jpeg" width="200px">
</p>

## Project management
<!--
Software project management is the art and science of planning and leading software projects, in which software projects are planned, implemented, monitored and controlled.

In the context of ESOF, we recommend each team to adopt a set of project management practices and tools capable of registering tasks, assigning tasks to team members, adding estimations to tasks, monitor tasks progress, and therefore being able to track their projects.

Common practices of managing agile software development with Scrum are: backlog management, release management, estimation, Sprint planning, Sprint development, acceptance tests, and Sprint retrospectives.

You can find below information and references related with the project management: 

* Backlog management: Product backlog and Sprint backlog in a [Github Projects board](https://github.com/orgs/FEUP-LEIC-ES-2023-24/projects/64);
* Release management: [v0](#), v1, v2, v3, ...;
* Sprint planning and retrospectives: 
  * plans: screenshots of Github Projects board at begin and end of each Sprint;
  * retrospectives: meeting notes in a document in the repository, addressing the following questions:
    * Did well: things we did well and should continue;
    * Do differently: things we should do differently and how;
    * Puzzles: things we don’t know yet if they are right or wrong… 
    * list of a few improvements to implement next Sprint;

-->

### Sprint 0

<p align="center" justify="center">
  <img src="documentation/Sprint 0 End.png">
</p>

### Sprint 1
<p align="center" justify="center">
  <img src="documentation/Sprint_1_Beginning.png">
</p>

<p align="center" justify="center">
  <img src="documentation/Sprint_1_End.png">
</p>

#### Retrospective - Sprint 1

In this sprint, we weren't able to finish all the issues in the backlog, mainly due to merge problems and issue dependencies.

For the following sprints, we'll take more precautions to avoid this problem, such as:

- Issues that depend on one another, try to assign them to the same person if not possible create a midpoint deadline;
- Try to have the product ready two days before the sprint ends;
- Spend the last two days testing the product.

### Sprint 2
<p align="center" justify="center">
  <img src="documentation/Sprint_2_Beginning.jpg">
</p>

<p align="center" justify="center">
  <img src="documentation/Sprint_2_End.png">
</p>

#### Retrospective - Sprint 2

This sprint went a lot better than the last. We were more organized and were able to split the tasks so that no one was dependent on someone else.

The demo did not go very smoothly due to lack of preparation. For the following sprint we will prepare the demo to show all implemented features in a single device without any hiccups.

### Sprint 3

<p align="center" justify="center">
  <img src="documentation/Sprint_3_Beginning.png">
</p>

<p align="center" justify="center">
  <img src="documentation/Sprint_3_End.png">
</p>

#### Retrospective - Sprint 3

The last sprint went well, a lot of work was done. Some small bugs were identified but all major features were implemented succesfully within the defined timeframe.

### Final Release

<p align="center" justify="center">
  <img src="documentation/Final_Release_Beginning.png">
</p>