# Changelog

## [1.0.3] - 2025-05-30
### Fixes
- Fixed redirecting between plant marker (in map) and plant page
- Fixed hamburger menu styling
- Improved UX when reloading the points in home page
- Fixed specific error mensagens in login screen
- Changed all text to montserrat
- Fixed styling of toggle button in Auth page and Ranking
- Fixed can't change email to some as other user
- Reworked how map clusters are drawn
- Fixed fetching pins creating multiple instances of the same plant species

## [1.0.3] - 2025-05-23
### Added
- Added Dark Mode
- Added Hamburger menu
- Password reset functionality
- Pagination to ranking and always showing current user in a banner at the bottom of the screen
- Added markdown parsing for the plant description
- Added user points and number of species found to the home page
- Added clusters to map
- Added tab to ranking to differentiate between all time points and weekly points, weekly pointss reset every monday
- Added profile edit (username, email and password)
- Added Ranking Highlight to the logged in user
- Added Avatars unlockable with points
- Added password eye icon

### Fixes
- Camera usage on start-up (it no longer activates the camera as soon as the user logs in)
- Fixed a bug when calculating the points for plants that were not already in the database
- Response handling when adding species to collection
- Flash was not correctly initialized when flipping camera
- Fixed some issues with displaying multiple images and multiple finding locations
- Fixed points displayed for new species was 13, changed it to the correct value, '10'
- Fixed fetching logic on map to be more efficient
- Fixed drawing logic on map to be more responsive
- Fixed most problems identified by flutter, such as file names, private fields, non-final fields, etc...
- Fixed login errors not showing
- Fixed ranking page in darkMode
- Improved authentication to use widgets
- Fixed plant card duplication bug in Home page
- Fixed incorrect points display in Ranking Page
- Fixed incorrect leaderboard display in Ranking Page

## [1.0.2] - 2025-05-2
### Added
- Generating plant common name and description using Gemini AI
- Added points system, awarded through the identification of plants, with diminishing returns for the identification of plants species already found.
- Sign up page is now responsive to errors.
- Added full functionality for map, displaying user's location, pins for each plant finding and a search bar to allow the user to see other user's plant findings.
- Added Ranking Page's frontend
- Added photo gallery to Camera Page
- Added Plant Page widget that displays the corresponding plant's information
- Added Plant identification using photos from camera
- Added Plant identification Pop-up with error handling
- Added location of plant identification to the database
- Added search bar to the main page

### Fixes
- Fixed padding on plant names (common and scientific) on gallery cards

## [1.0.1] - 2025-04-11
### Added
- Sign Up logic working, with functional firebase authentication through username instead of email.
- Display plants from a user collection in the homepage
- Working Firebase Storage. Functionality to identify and store images in Firebase and retrieve them to display in the collection.
- Camera page accessing the devices existing cameras with working flash (when existent), can cycle through all available cameras and can take up to 5 photos

## [1.0.0] - 2025-03-28
### Added
- Initial release with simple log in, plant identification through file loading and map.
