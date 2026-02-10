# BoxFinder MVP Spec (iOS 17.6+)

Goal:
- Track storage containers ("boxes") with:
  1) box photo (how the box looks)
  2) location photo (where the box is stored)
- Add item photos to a box (photo of contents).
- Each item photo has tags (auto later; manual for MVP).
- Search by keyword -> show matching boxes + where they are.

Tech:
- SwiftUI
- SwiftData
- Photos stored in app Documents directory; DB stores relative file paths.

Core screens:
- TabView:
  - Boxes: list, create box, box detail
  - Search: search by tags/name, show results

