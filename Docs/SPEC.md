# AMS Reading Companion — specification, version 0.10 (16 December 2026)

Platforms: iPhone, iPad, Mac.

## 1. Purpose
- One shelf for every book owned in three stores (Rakuten Kobo, Apple Books, Amazon Kindle) plus own files.
- Shows what is owned and where; prevents buying a book twice; helps move lock-free books.
- Never removes a store's copy lock. A locked book opens only in its own store's app or reader.

## 2. What is on the shelf
- Bought ebooks, audiobooks, own files (EPUB, PDF).
- Free samples are left out.

## 3. Where the lists come from
- The Mac collects the lists each time the app opens and when Refresh is pressed in Settings (`refresh-lists`).
- Settings shows per store the number of books found and when (`import-apple`, `import-kindle`, `import-kobo`).
- iPhone and iPad cannot read the stores; they show the same shelf through iCloud.
- Workflow: after buying, open the store's Mac app once so it syncs, then open the app on the Mac.

### 3.1 Apple Books
- Whole list, read from the Books app on the Mac.
- 17 Nov 2026: 299 ebooks, 78 audiobooks, 22 PDFs; 23 of them own files.

### 3.2 Kobo
- Whole list, read from Kobo's Mac app (installed 17 Nov 2026; sign in once, let it sync).
- NOT YET checked against the real Kobo list.

### 3.3 Kindle
- The Kindle Mac app keeps only a small list from its latest sync, not the library. On 17 Nov 2026 it listed 16 entries: 1 bought book, 3 built-in dictionaries and 12 nameless entries (title only dashes). After the rule below, 1 remains: the bought book. (One dictionary appears twice in the list, once with and once without a purchase date; the reader takes the first, so it is left out too.)
- A Kindle entry is treated as built-in and left out when its purchase date is empty or its title has no letter or digit; personal documents (type PDOC) are exempt.
- Settings counts the books on the shelf that came from Kindle, not the size of the Kindle library.
- Amazon's website cannot be read by a helper; the full Kindle list comes in through Import Kindle list or Add a book.
- Three ways in: (1) new purchases from the Kindle Mac app after it has synced; (2) a one-time list file of the whole library, Settings › Import Kindle list (`import-kindle-file`; Amazon's page saved as a PDF, or a CSV or JSON file with title, author and Amazon's book number per book); (3) by hand with Add a book.

### 3.3.1 Amazon PDF reader (`KindlePDFText`, 0.3)
- The owner signs in at Amazon in his own browser, opens "Manage Your Content and Devices" › Books (sorted by Acquired) and saves the page as a PDF. The app reads the PDF's text (`PDFText`); no network.
- File extension `.pdf` selects this reader. The text must look right (contains "Manage Your Content and Devices" or a line "Acquired/Purchased/Borrowed on <Month> <d>, <yyyy>"); otherwise the note says it is not Amazon's book list. An unreadable PDF: "That PDF could not be read."
- Reading rules: each acquired-date line closes one book; the two text lines directly above it are the title (earlier) and the author (later). Noise lines (buttons, page numbers, "Shared with", "In 1 Device", timestamps, links, copyright) are skipped. A line "READ" right after a book marks it Finished. Books with the same title letters and author within one file are taken once. The book's store id is `title-<letters of the title>`; kind ebook; purchase date from the acquired line (noon UTC).
- "Showing 1 to 25 of 33 items": when the total is larger than the shown count, the note adds "Amazon shows 25 of your 33 books per page: save its next page as a PDF too."
- Result note in Settings (`import-file-note`): "<n> Kindle books in the file: <a> new on the shelf, <b> were already there." Nothing found: "No books found in that file. …"
- A device with a newer shelf file (read-only) cannot import and says so.
- Repeat rule: a book a list file brings again (same title, same store, not a hand copy) adds no second copy of that store; only missing details are filled in.

### 3.4 Removal rules
- Apple Books and Kobo lists are the truth: a book that leaves a list leaves the shelf at the next read.
- An empty list (for example signed out) removes nothing.
- An item a reader marks as sample/built-in is never added, and a copy with the same store id already on the shelf from that same reader is removed (the book goes with it when that was its only copy and it is not a wish).
- Kindle books are never removed automatically.

## 4. One book, several stores
- Same title and author in two stores = one book with two store marks.
- Matching ignores capitals, accents, subtitle after a colon, a leading "The"; "Herbert, Frank" = "Frank Herbert".
- Same kind (ebook or audiobook) in two stores: "Owned twice". Ebook plus its audiobook is not "twice".

## 5. Main screen
- List of all shelves: `shelf-list`; each shelf `shelf-<id>`; each cover tile `book-<shelf id>-<book id>`. Heading in its own colour, a row of covers scrolling sideways. Above the shelves: the "What next?" card (5.1).
- Order and colours (all rules use owned books, i.e. with at least one copy, not removed):
  1. Reading now (`reading`, purple): status Reading AND not gave up AND (set by hand, OR the store gave no last-opened day, OR last opened within 90 days before the newest last-opened day of any owned book). Newest opened first.
  1a. Up next (`upnext`, indigo), right under Reading now (0.5): the Up next list (5.5) in the owner's order; title "Up next · n". Left out when empty.
  1b. (0.6) Kept filters (`saved-<id>`, sea blue), one shelf each in the order they were kept, title "<name> · n", note "No book fits this filter now." when empty (see 5.10).
  1c. (0.8) New on the shelf (`new`, plum): owned books bought, or, when no purchase day is known, first seen, in the last 30 days; newest first; not put away. Stands after Up next. Left out when empty.
  2. Not read yet (`unread`, red): status Not read only (since 0.3 started books are no longer here), newest purchase first, with count, e.g. "Not read yet · 84".
  2a. (0.8) Waiting longest (`waiting`, rust): status Not read AND never opened AND bought a year or more ago; the longest wait first; at most 20. Stands after Not read yet. Left out when empty.
  3. One shelf per series with 2 or more owned books (`series-<plain name>`, green), in series order, with the series note (5.2).
  4. Set aside (`aside`, brown): status Reading AND not gave up AND not on Reading now (started, not opened in the 90 days before the latest reading). Newest opened first; title "Set aside · n". Reading now and Set aside never share a book. Before 0.3 these stood under Not read yet (real data 17 Nov 2026: 72).
  5. Lock-free (`lockfree`, lime), by title
  6. Audiobooks (`audio`, amber), by title
  7. Bought twice (`twice`, pink), by title: a book with copies of the same kind (to read, or to listen to) in two different stores; own files do not count. Real data 17 Nov 2026: 7, of which 3 Kindle + Apple Books.
  7a. (0.7) Read + listen (`pairs`): titles owned both to read (an ebook or an own file, in any store) and to listen to (an audiobook, in any store). Not the same as Bought twice (same kind in two stores). Hidden or moved in Choose your shelves like the others (5.14). The book page says "You own this to read and to listen to".
  8. Finished (`finished`, grey), most recent first
  9. Gave up (`gaveup`, grey), by title: gave-up flag set AND status Reading.
  10. Wish list (`wish`, blue), always shown, newest first
- A book can stand on several shelves. Empty shelves are left out, except Wish list.
- 0.6: the usual order above is the default. `mainShelves()` shows the shelves in the owner's order without the hidden ones (5.14); the keys are the shelf ids, with `series` standing for every series shelf. Wish list can be hidden too.
- 0.6: the top bar has the filter button `open-filter` (iPhone and iPad: top left, so the four buttons on the right stay and the title "My Books" keeps its room; Mac: in the top bar). Under the What next? card a line `open-notes` ("Reading notes · n" with the newest note's words; "Reading notes" + "Nothing noted yet" with no notes; left out on an empty shelf) with the pen `new-note` at its right end (six top-bar buttons squeezed the title out on iPhone, seen in the picture round 18 Nov); at the very bottom a small line `open-changes` ("<store>: 3 came, 1 left · 18 Nov", 5.15), left out with nothing noted.
- Tapping a heading shows all its books in a grid (`shelf-all-<id>`), with sort and filter (5.3). 0.6: a series shelf's page has "All parts" (`series-all-parts`, opens 5.12) next to "Set length" (`series-length`); a kept filter's page has "Change" (`kept-change`, opens the sheet `kept-page`, 5.10).

### 5.1 What next? (`whatnext-card`, button `whatnext-another`)
- `whatNext(limit 8)` gives suggestions in this order, each book once, only owned books with status Not read:
  0. (0.5) The Up next books in the owner's order: the first with the reason "First on your Up next list", the others "Number <n> on your Up next list".
  1. For each finished book that has a series (most recently opened first): `nextInSeries` is an owned book with status Not read: "Next in <series>, after “<title>”".
  2. The newest purchase (needs a purchase date): "Your newest book".
  3. The remaining Not-read books with a purchase date, oldest purchase first: "Waiting since <Month yyyy>".
- The card shows the first idea; "Another" shows the next and wraps around; shown only when there are 2 or more ideas. No ideas: no card. Tapping the card opens the book.
- 0.6 "Surprise me" (`whatnext-surprise`, on the card): `surprise(not:)` picks a book by chance among the owned books with status Not read, never the one shown last when another exists; the card then shows it with the reason "A surprise from the books you have not started". "Another" (also shown while a surprise stands) returns to the ideas.

### 5.2 Series note
- When a total is known (a catalogue's, or the owner's own, see 5.8; `total` between max(highest number owned, books owned) and 200): "<owned> of <total>" and the gaps count up to the total. Otherwise "<owned> owned", with gaps only below the highest owned whole number.
- Then " · missing 2, 4 and 7" when 1 to 8 numbers are missing; with 9 or more missing, or a highest number over 200, the note has no "missing" part.
- Series knowledge is kept in the shelf file per series (plain name → total, volumes, date checked). See 14.1.

### 5.3 Sort and filter (shelf page)
- Four menus (0.5: language added): store (`filter-store`: all, Kobo, Kindle, Apple Books, Own file), kind (`filter-kind`: All kinds / To read / To listen), language ("Language": all languages, or one of the languages found among the shelf's books, the most books first), order (`filter-order`: Shelf order / By title / By author / Newest first). They start plain each time the page opens.
- To read: books with no copies (wishes) or with a non-audio copy. To listen: books with an audiobook copy. By author: author's last name, then title. Newest first: latest purchase date.
- When not plain: "Showing n of m." (`filter-count`), or "No book of this shelf fits."

### 5.4 Wide layout (iPad and Mac, 0.4)
- Threshold: the window's width is 760 points or more. Narrower windows (small Mac window, iPad in a narrow split) and the iPhone keep the old behaviour: a tap on a cover pushes the book's page, Back returns. Nothing changes on the iPhone.
- Wide: two parts side by side. Left: the shelves exactly as before (What next? card, coloured headings, rows of covers, the three buttons at the top). Right: the book's page (section 9) without leaving the shelves, in a part `book-pane`. Its width is 38 % of the window's width, at least 340 and at most 440 points.
- A tap on a cover selects that book and shows it on the right; a tap on another cover changes it. The selected cover has a purple frame.
- When the app opens, the first book of Reading now is selected. If there is none, the right part shows the line "Tap a cover and the book shows here." (`book-pane-empty`).
- A tap on a shelf's heading still opens that shelf's page (5, grid with sort and filter) on the left; a tap on a cover there also selects the book on the right. "Next in the series" (9) on the right selects the next book on the right.
- The selection is kept while the app is open and is not saved. A book that leaves the shelf (for example removed) empties the right part.
- Search, Add a book, Scan and Settings are unchanged (sheets). A book opened from Search still opens inside the Search sheet.
- Identifiers: `book-pane` (the right part), `book-pane-empty` (the line shown when no book is chosen).
- No change to the data: file format stays 2; no new lookups.

### 5.5 Up next (0.5)
- Data: `upNext` (ordered list of book ids) and `upNextChanged` (time of the last change) in the shelf file.
- Only a book on the shelf (at least one copy, not removed) with status Not read can stand on the list. Ids that cannot are dropped; each book once.
- Book page: button "Add to Up next" for such a book; when it is on the list, "Take off Up next". Adding puts it at the end.
- Shelf `upnext` (indigo, "Up next · n"), under Reading now. On its page, "Change order" opens a page where books are moved up or down or taken off, with Cancel and Save (Escape on the Mac is Cancel). Save writes the new order and the change time.
- A book that is started (Reading) or finished leaves the list by itself, and the change time is set.
- Merge between devices: the list with the newer `upNextChanged` wins whole; the two lists are not mixed.
- What next? offers the Up next books first (5.1).

### 5.6 Your reading: Year and Numbers (0.5)
- A small button in the top bar of the main screen (the calendar button) opens the page "Your reading" (`year-page`) with a switch (`year-switch`) between "Year", "Numbers" and (0.8) "Authors" (part `year-part-authors`; parts are `part-<name>`). Done: `year-done`.
- Year: one block per year that has a finished book, the latest year first, and always the current year. Heading "<year> · <n> books" (`year-heading-<year>`); under it the finished books, the latest finishing day first, each with stars and the finishing day (`year-book-<id>`).
- Goal: "Set goal" (`year-goal-button`) opens a sheet with a number field (`goal-field`), Cancel (`goal-cancel`) and Save (`goal-save`). The goal is stored for that year (`goals`, year → count, with `goalsChanged`, the time of the last change). A goal holds for the following years until changed: the goal for a year is the one set for it, else the latest one set for an earlier year. Empty or 0 = no goal from that year on. At most 999.
- Goal line (`year-goal-line-<year>`): "<finished> of <goal> · goal reached" when finished is at least the goal. In the current year otherwise: due = goal × day of the year ÷ days in the year, rounded down; finished above due: "· <n> ahead"; below: "· <n> behind"; equal: "· on track". A year that is over shows only "<finished> of <goal>".
- Merge between devices: the goals with the newer `goalsChanged` win whole.
- Finishing day (`finished` on the book; `finishedDay` is the day that counts): today when the owner marks a book Finished; the day the store last saw the book open (`lastOpened`) when a store reports it finished; a book finished before 0.5 (no `finished`) counts on its `lastOpened`. On a finished book's page the day can be corrected (`setFinishedDay`; only a finished book has one). Finished books with no day at all stand under "Day not known" (`year-unknown-heading`).
- Numbers (`numbers-page`): books (owned), wish list, lock-free, bought twice; bars by store (a book in two stores counts in both), by kind (ebooks, audiobooks, PDFs; a book held both ways counts in both), by reading status (Not read yet, Reading now, Set aside or gave up, Finished), by language ("Not known" last), bought per year, finished per year; the average of the owner's stars (`numbers-stars`) when something is rated. Lines: `numbers-line-<title>-<name>`, figures `numbers-figure-<name>`.

### 5.7 Language (0.5)
- Every book can carry `language` (a two-letter code such as `sv`, `de`, `en`) and `languageByHand` (true when the owner set it).
- Source: Apple Books and Kobo tell it for most books (codes like "sv-SE", "swe" or "Swedish" are read as `sv`); Kindle does not. Where no store tells and the owner has not set it, `BookLanguage.guess` fills a careful guess from the title: only Swedish, German or English. "å" in the title = Swedish; "ß" = German; a title with fewer than 12 letters gets no guess (apart from å and ß); otherwise the system's language recognition, limited to those three, must be at least 80 % sure. The guess is not an owner's change (the book's change time stays).
- A language set by hand (`languageByHand`) is never overwritten, by a store or a guess.
- A store's word beats an earlier guess. A book held in two stores keeps the language it has (two stores that disagree must not flip it back and forth).
- Housekeeping after the Mac read the stores' lists (`tidy`, no book's change time moves): a guessed language where there is none; a book finished before 0.5 gets its finishing day fixed to the day it was last opened then (so opening it again later does not move it to another year); books a store has seen started leave the Up next list.
- Between two devices: a language or finishing day found on one side is carried to the other when that side has none; a series total typed by hand on one device stays when the other device asked a catalogue later.
- Book page: "Language" shows it and lets the owner change it. Shelf page: the sort and filter has "Language" (5.3). Numbers counts per language (5.6).

### 5.8 Series length by hand (0.5)
- Series page: "Set length" opens a sheet to type how many books the series has, with Cancel and Save. Stored in the series table (`total`, `byHand` = true, 1 to 200). The heading then reads e.g. "3 of 7 · missing 2, 4, 6 and 7".
- A number by hand is not changed by a catalogue's answer. An empty field (or 0) removes the number (`total` empty, `byHand` false); a catalogue may fill it again.

### 5.9 Save the shelf as a list (0.5)
- Settings › "Save the shelf as a list" (`settings-list-pdf`, `settings-list-table`).
- "PDF": a printable list of every shown book by title, wishes last: title, author, series, stores, status, stars.
- "Table": a comma-separated file a spreadsheet opens (heading line first, one line per book, same order). Columns: Title, Author, Series, Number, Stores, Kind, Language, Status, Finished, Stars, Note, Bought, Lock-free. Status: Not read, Reading, Finished, Gave up or Wish. Days as yyyy-mm-dd. Lock-free: "yes" or empty.

### 5.10 The big filter and kept filters (0.6; `FilterResultsPage`, `FilterMenus`, `BookFilter`, `SavedFilter`)
- Button `open-filter` (iPhone and iPad: top left; Mac: top bar) opens the page "All books" (`results-page`, route `.results`) straight away: every book of the shelf as covers `result-<id>`, and above them one row of small menus (pills). The page is pushed onto the shelves' stack (on a wide screen it shows on the left). Menus: Store (`filter-menu-store`), Kind (`filter-menu-kind`), Language (`filter-menu-language`), Status (`filter-menu-status`), More (`filter-menu-more`). More holds Your stars, Bought, Finished, Tags (each a small menu inside) and Lock-free. Items: `filter-store-<kobo|kindle|apple|own>`, `filter-kind-<ebook|audiobook|pdf>` (To read, To listen, PDF), `filter-language-<code>` and `filter-language-unknown` ("Not known"), `filter-state-<unread|reading|aside|finished|gaveUp|wish>`, `filter-stars-<3|4|5|0>` ("3 or more", "4 or more", "5", "None yet"; one at a time), `filter-bought-<year>` (the 3 latest years) and `filter-bought-earlier`, `filter-finished-<year>` (the 5 latest years), `filter-tag-<plain tag>`, `filter-lockfree`. A menu lists only what the shelf has (a store or kind with no book is left out; Tags and Lock-free only when there are some). Existing `filter-store`, `filter-kind`, `filter-order`, `filter-language`, `filter-count` stay the menus of a shelf page (5.3). Gone since the look "menus above the books": `filter-page`, `filter-show`, `filter-keep`, `results-change`, `results-words`.
- Rule (`books(matching:)`): inside one group a book needs ONE of the choices; across groups ALL groups must fit; an empty group does not narrow. Stars: n = n or more; 0 = no stars yet; 5 = 5. Bought: purchase year among the years, or before the "Earlier" year (the oldest of the 3 shown); a book with no purchase day never fits. Finished: year of `finishedDay`. Tags: any tag of the book (compared plainly, `tagKey`). Status: `state(of:)` gives wish (no copies), not read, reading now, set aside (Reading, outside the 90-day window), gave up, finished. Pool: owned books; with Wish under Status also wishes. Result sorted by title.
- Menus: each choice is a tick; several can be ticked. iPhone and iPad: the menu stays open while ticking; Mac: it closes after each tick. The books change at once; there is no "Show" button. A menu with nothing ticked is an outline with the group's name; with a tick it is full colour and shows the choice ("Kobo", "Kobo +1" with more; More shows "More · 2"). `filter-clear` "Clear" stands at the end of the menu row once something is ticked.
- Count line `results-count` under the menus: "n of m books" (e.g. "42 of 469 books"); with Wish ticked just "n books"; "No book fits." when none. `results-keep` "Keep" in the top bar, once something is ticked (hidden when read-only): name alert (`filter-keep-name`, suggested from the choices in words, at most 40 letters; Cancel / Save), then `results-kept` ("Kept as the shelf “<name>”. It is on the main screen."). A tap on a tag on a book's page (5.13) opens this page with that tag ticked.
- Kept filter: `savedFilters` in the shelf file (id, name, filter, changed, removed). `keepFilter` needs a name and a non-empty filter. The shelf id is `saved-<id>`; the page `shelf-all-saved-<id>`. "Change" (`kept-change`) opens the sheet "Change shelf" (`kept-page`): name `filter-name`, the same row of menus, line `kept-count` ("5 books fit"), `filter-remove` "Remove this shelf" (asks; the books stay; the shelf is marked removed, not deleted), Cancel `filter-cancel` (Escape) and Save `filter-save` (needs a name and choices). A removed filter's page closes itself.
- Between devices: kept filters merge one by one, the newer `changed` wins (a removed one stays as a marker).

### 5.11 The author's page (0.6; `AuthorPage`, route `.author`)
- Book page: the author's name is a button `book-author` (only where the page has a stack to push on: not on a book opened inside Search).
- `books(by:)`: every shown book (owned and wished) whose first author's last name equals (`authorKey`); series first by series and number, then by title; wishes last. Page `author-page`; count line `author-count` ("5 books · 4 on your shelf · 1 wished · 2 finished"); groups "On your shelf" and "Wish list"; rows `author-book-<id>` (cover, title, series · number, state, store marks); empty: `author-empty`.

### 5.12 The series' page (0.6; `SeriesPage`, route `.series`)
- Book page: the series line is a button `book-series` (same limit as the author). Also "All parts" (`series-all-parts`) on a series shelf's page.
- `seriesParts`: every part from 1 to the length in order; length = the catalogue's or the owner's total, else the highest number (max 200). A part is owned, wished (a wish with a number) or missing; books without a whole number come last. Page `series-page`; head: the author most books have; count `series-count` ("3 of 7 owned · 1 finished · 1 wished · 3 missing"; "3 owned" when nothing is missing or wished); parts `series-part-<n>` (number badge, title, state and a tick for an owned part, "On your wish list", or for a missing part the catalogue's title or "Title not known").
- A missing part: `series-wish-<n>` "Wish" (`wishSeriesPart`): a wish with the catalogue's title, else "<Series> <n>", the series' author, series and number set, in its place. A title the owner already has is not doubled (the existing book keeps its own place).
- `series-set-length` "Set length" opens the sheet of 5.8 (hidden when read-only).

### 5.13 Tags (0.6; `TagsPage`)
- `book-tags-edit` ("Add" with none, else "Edit") opens `tags-page`: chips of the book's tags (on) and the tags in use elsewhere (with counts) `tag-<key>`, field `tags-field`, `tags-add`, Cancel `tags-cancel`, Save `tags-save`. `-show <word> -tags` opens it.
- Rules (`cleanTags`): trimmed, inner white space made one space, at most 30 letters, each once by its plain form (no capitals, accents). `allTags()`: tags on shown books, the most used first. Book page: the tags as chips `book-tag-<key>`; a tap opens the result page (5.10) for that tag.
- Search (7) and the big filter (5.10, under More › Tags) find tags.

### 5.14 Choose your shelves (0.6; `ShelvesChoicePage`; renamed "Main screen and shelves" in 0.8, see 5.31)
- Settings › "Choose your shelves" (`settings-shelves`) opens `shelves-page`. One line per key in the owner's order: reading, upnext, kept filters, unread, series (all series shelves as one line, "n series"), aside, lockfree, audio, twice, finished, gaveup, wish; tick `shelves-tick-<key>` (show or hide), arrows `shelves-up-<place>`, `shelves-down-<place>`, count ("empty now", "n books"). `shelves-reset` "Back to the usual order" (applies on Save), Cancel `shelves-cancel` (Escape; "Done" when read-only), Save `shelves-save`.
- Data: `shelfOrder`, `hiddenShelves`, `shelvesChanged`. Empty `shelfOrder` = usual order. A key the order does not know: a kept filter goes to the front, others to the end. A hidden shelf keeps its books; its page still opens from elsewhere. `-page shelves` (with `-settings`) opens it.
- Between devices: the side with the newer `shelvesChanged` wins whole.

### 5.15 What changed (0.6; `ChangesPage`, `ChangeEntry`)
- After each read of a store on the Mac (`apple`, `kobo`, `kindle`), `noteChange` remembers the titles that came and left (at most 40 named, with the full counts `cameCount`, `leftCount`). Not remembered: a store's very first read (no earlier `imports` entry), a read that changed no title, an imported Kindle list file. The latest 40 entries are kept, newest first (also after a merge: put together by id). A shelf from before 0.6 starts empty.
- Settings › "What changed" (`settings-changes`) and the line `open-changes` at the bottom of the main screen open `changes-page`: per entry `changes-entry-<n>` "<store> · <d MMMM yyyy>", "+" lines for books that came, "−" lines for books that left, "and <n> more came/left"; empty: `changes-empty`; Done `changes-done`. `-page changes` opens it.

### 5.16 Reading notes (0.6; `ReadingNote`, `NoteKind`, `NoteEditPage`, `NotesPage`)
- Pen `new-note` (main screen, right end of the "Reading notes" line): a new note for `noteBook` (the first book of Reading now, else the first of Up next, else the first owned); with no book, or read-only, it opens the notebook. Sheet `note-page`: book line `note-book` (opens a picker `notebook-search`, `notebook-row-<id>`, `notebook-none`, `notebook-cancel`; Reading now and Up next while the field is empty), kinds `note-kind-<id>` (with the kind's colour dot) and `note-kinds-edit` ("Your own…"), text `note-text`, `note-type` (focus), `note-speak` (Speak / Stop), `note-photo` (Photo of the page), page field `note-page-field`, `note-trouble`, Cancel `note-cancel` (Escape), Save `note-save` (needs words and a kind). A changed note also has `note-share` (one note as words) and `note-remove` (asks). The book can be changed on an existing note. `-notes` opens the notebook, `-newnote` a new note.
- Speak (`Dictation`): asks once for speech and for the microphone; language of the book (sv, de, en) else the device's; on the device itself where it can; text joins the note. Trouble words in `note-trouble`.
- Photo of the page (`PageTextReader`, `PageLinesPage` `page-lines`): iPhone and iPad take a picture with the camera (the photo library when there is no camera); the Mac opens a picture file. Vision reads the lines (sv, en, de), top to bottom; the owner ticks lines `lines-row-<i>` (`lines-all`, `lines-none`), `lines-use` "Use <n> lines" (all lines when none ticked), `lines-cancel`; a line ending in a hyphen joins the next without it. States: `lines-reading`, `lines-none-found`.
- Data: notes `notes` (id, bookID, text, kind, page, made, changed, removed); kinds `noteKinds` (id, name, colour) with `noteKindsChanged`. Start kinds: Quote (purple), Thought (gold; a kind saved with the old colour name "teal" shows gold, `Theme.legacy`), To do (red), Word to look up (blue); own kinds get green, pink, indigo, amber, brown in turn. A removed kind's notes stand under "Other" (`kindsInUse`). A removed note is a marker (`removed`); notes of a book no longer shown are hidden. Note text: a kind name at most 30 letters, a name already there adds nothing.
- Book page: "Reading notes · n" with `book-new-note`, rows `book-note-<id>`, and `book-notes-send` ("Send all <n> notes as one page"; one note: "Send this note as a page").
- Notebook `notes-page` (Done `notes-done`, `notes-new` "New note", empty `notes-empty`): all notes, the newest first (`notes-note-<id>`), kinds on top as chips `notes-kind-all`, `notes-kind-<id>` (`notes-kind-other`) with counts; a tap opens the note (not when read-only). The arrangement is the owner's pick of 18 Nov 2026 (`NotesPage.arrangement = .notebook`; "book by book" is kept in the code, unused).
- Kinds page `kinds-page` (Settings › "Kinds of notes" `settings-kinds`, and "Your own…"): per kind name field `kind-name-<id>` (rename on Return or leaving the field) and `kind-remove-<id>` (asks), new `kind-new` + `kind-add`, Done `kinds-done`. `-page kinds` (with `-settings`) opens it. The last kind cannot be removed (its remove mark is hidden; `removeKind` refuses). Read-only: fields and marks are disabled.
- Sending (`noteText`): body (a quote in quotation marks), blank line, "— <Kind>, “<Title>” by <Author>, page <n>" (a bare number becomes "page n", else the owner's words). `notesPage`: Markdown "# Notes on “<Title>”", a line "<Author> · n notes · <d MMMM yyyy>", then "## <Kind>" per kind in use, the oldest note first; a quote as "> “…”", others as "- …", with "(page n)". Sent with the system Share sheet (any app, for example PARAGON).
- Between devices: notes merge one by one (newer `changed` wins); the kinds list wins whole by `noteKindsChanged`.

### 5.17 Correct a book (0.6; `CorrectBookPage`)
- Book page, bottom: `book-correct` ("Correct title, author or series", with "(corrected by you)" once done; hidden when read-only). Sheet `correct-page`: `correct-title`, `correct-author`, `correct-series`, `correct-number`, Cancel `correct-cancel`, Save `correct-save` (needs a title). `-show <word> -correct` opens it.
- `correct`: sets title (empty keeps it), author, series and number (an empty series clears both) and `detailsByHand`. From then on a store's list no longer changes title, author or series of that book (`take`, `fill`). The first correction keeps the words from before in `storeDetails` (title, author, series, number); by them the book is still matched when another store lists it or the Share check asks (`isSame`). `uncorrect` (`correct-undo` "Use the store's words again", only for a corrected book) puts those words back at once, clears `storeDetails` and `detailsByHand`.

### 5.18 What it is about (0.6; `AboutLookup`)
- Book page part "What it is about" (`book-about`, `book-about-more` More/Less when over 260 letters; text at most 5 lines when closed) with "From the publisher, as a catalogue lists it." Shown only when a text is known. Data per book: `about`, `aboutChecked`.
- When a book's page opens (`lookUpAbout`): asked when `about` is empty and not asked in the last 30 days; not in `-sampleData`, not read-only. Apple Books first (iTunes Search, Sweden, ebook then audiobook, first hit that is the same book with a description), then Open Library (search, then the work's description). Only title and author are sent. Cleaned to plain text (HTML removed, entities decoded), at most about 2,000 letters, at least 40. "Found" stores the text; "nothing known" stores `aboutChecked`; "could not reach" stores nothing (asked again later). Not the owner's change: the book's `changed` stays; a text found on one device is carried to the other.

### 5.19 Progress on covers (0.6)
- `coverProgress`: for a book with status Reading, not gave up, whose store reported `progress` between 1 % and 99.5 %. A thin bar along the bottom of its cover tile (`cover-progress`; white on dark, width = share read) on every shelf and grid; the book page says "<n> % read" (`book-progress`). The percent comes from the store (Apple Books and Kobo), read on the Mac; Kindle gives none.

### 5.20 Search in the notebook (0.7)
- A search field on top of `notes-page`. It shows the notes that hold every word typed (all words must match), in the note's text, its page, its kind's name, or the title or author of its book. Capitals and accents do not matter. It works together with the kind chips (`notes-kind-all`, `notes-kind-<id>`, `notes-kind-other`): a note must fit both. Nothing is stored.

### 5.21 Quote of the day (0.7)
- Under the `open-notes` line on the main screen: one of the owner's own notes of the kind Quote, with the book it is from. Same quote all day; the next day the next quote, in turn, so every quote gets its day. A tap opens the note. No quotes written (or a read-only shelf cannot open it): no line. Nothing is stored; the pick follows from the day and the list of quotes.

### 5.22 "Just finished" card (0.7)
- On top of the main screen: when a book became Finished within the last 14 days and has no stars yet, a card "Just finished · <title>. How was it?" with five stars, one line for a few words, "Save" and "Not now". Save writes the stars and the words as the book's own "Stars and note" (the same fields as 9). "Not now" is remembered on that device only (not in the shelf file). Giving stars on any device ends the question everywhere. One card at a time, the latest finished book first.

### 5.23 "Send these" (0.7)
- In the notebook: a button sends exactly the notes that show (after search and kind) as one page, book by book; each note with its kind in front and its page. Sent with the system Share sheet (any app, for example PARAGON).

### 5.24 Cover wall (0.7)
- A shelf's page (`shelf-all-<id>`) and the page "All books" (5.10) have one small button in the top bar that switches between the list and a wall: a full grid of covers with no words. A tap on a cover opens the book. The choice is remembered on the device; one switch for all shelves; not in the shelf file.

### 5.25 Library check (0.7)
- On the page of a wish-list book: "At the library?" asks LIBRIS (Sweden's national library catalogue) whether libraries have the title, and shows in which forms (paper book, e-book, audiobook) with a button "Open at the library" that opens the catalogue's page for the title. Only the title and the author are sent. It tells that libraries in Sweden list the title, not which one. When the catalogue cannot be reached it says so; nothing is remembered as "not there".

### 5.26 Your authors (0.8; `authors-list`, `authors-search`, `authors-order`, `year-part-authors`)
- Third part of "Your reading" (5.6): one row per author of the owned books and wishes, with the counts owned, read, reading, not read and wished. Search field `authors-search`; order `authors-order`: "Most books" or "A to Z". A tap opens the author's page (5.11). Authors are told apart by last name plus the first letter of the first name. Launch option `-authors`.

### 5.27 The stores' collections as tags (0.8)
- The Mac reads, together with the book lists, the owner's own collections in Apple Books and own shelves in Kobo, and keeps them on the copy in the shelf file (new per-copy field). They show as tags on the book (5.13) and work in the big filter (5.10, More > Tags) and in the search (7) like own tags. The stores' built-in ones (Books, Audiobooks, Finished, Want to Read and the like) are left out. They cannot be removed in the app; the tag page lists them apart with the line "These come from your collections in Apple Books or Kobo. Change them there."
- Not proven against the owner's real Apple Books and Kobo.

### 5.28 Put a book away (0.8; `book-putaway`, `book-takeout`, `settings-putaway`, `putaway-page`)
- Book page of an owned book: "Put away" (`book-putaway`, asks first) sets a put-away mark on the book. A put-away book leaves every shelf, count, What next? and Surprise me; Search still finds it, marked "Put away". Settings > "Put away · N" (`settings-putaway`) opens `putaway-page`, listing them with "Take out again"; the book page offers the same (`book-takeout`). Launch option `-settings -page putaway`.

### 5.29 Join two books (0.8; `book-join`, `join-page`, `join-save`)
- Book page: "Same book as another..." (`book-join`) opens `join-page`: choose the other book (likeliest first: same author), then "Join" (`join-save`), which asks once more. The other book's copies, notes, tags and Up next place move to this book; stars, note, cover, series and finishing day are taken over where this book has none; the further-along status wins. The other book leaves the shelf. It cannot be undone; the stores' lists keep both copies on the one book from then on.
- Not proven on two real books.

### 5.30 Change several at once (0.8; `select-start`, `select-done`, `select-all`, `select-tag`, `select-status`, `select-upnext`, `select-putaway`)
- A shelf's page and the big filter's page have "Select" (`select-start`). Tapping a cover ticks it (list and cover wall); "All" (`select-all`); "Done" (`select-done`). A bar at the bottom: Tag... (`select-tag`), Status Not read / Reading / Finished (`select-status`), Up next (`select-upnext`), Put away (`select-putaway`, asks first).

### 5.31 Main screen and shelves (0.8; was "Choose your shelves", 5.14)
- Settings > "Main screen and shelves" (`settings-shelves`) starts with five switches: Just finished card, What next? card, Reading notes line, Quote of the day, What changed line. Saved with Save like the shelves; kept in the shelf file (the list of switched-off parts); the same on all devices. The shelf list (5.14) also holds `new` and `waiting`.

### 5.32 To do tick boxes (0.8; `note-tick-<id>`, `notes-todo-count`)
- A note of the kind To do has a tick box `note-tick-<id>`: tap to tick it off or open it again; the note stays, struck through ("done" on the note, kept in the shelf file). The Reading notes line on the main screen says how many to dos are open ("2 to do"; `notes-todo-count`); the To do chip in the notebook counts the open ones; the note's edit page has a switch "Done".

### 5.33 Library check for a series (0.8; `series-library-<number>`)
- On a series' page (5.12) each missing or wished part that has a title has "At the library?" (`series-library-<number>`), the same check as 5.25 (LIBRIS; forms, not which library; only title and author are sent).

## 6. Cover marks
- Store signs (0.9, `StoreDot`, letters from `BookStore.short` in ReadingCore): a capsule at least 13 pt tall with white bold rounded 8.5-pt letters on the store's fixed fill colour (the same day and night, `Theme.storeFill`): A = Apple Books (grey), Ko = Kobo (red-orange), Ki = Kindle (blue), F = own file (slate; teal before 0.9, which looked like the lock-free mark). No two stores share letters (rule test `testEveryStoreHasItsOwnSign`). Before 0.9: an 8-pt dot in colour only. The same sign stands on the book page beside each copy and in Settings beside each book list.
- Key line on the main screen (0.9, `StoreKeyLine`, id `store-key`): above the shelves, after the quote of the day, when the shelf owns any book: "Shops:" and, for each store that stands on the shelf (in the order A, Ko, Ki, F), its sign and name ("own file" for F). One line, shrinks to 80 % before it cuts.
- Open-lock mark (lime) when lock-free; headphones mark for an audiobook; bookmark for a wish.
- Every mark and colour with its meaning: How it works › Signs in this app (0.9, `SignsView`, id `guide-signs`, 22 signs).
- No cover picture: coloured tile with the title (eight colours by the title; 0.10: the teal-green one became dark brick red, also in the widget).

## 6.1 Stars (0.9 fix)
- `StarsView` with a `tap`: the tapped star n becomes the rating, also when n already is the rating (`StarRule.tap`; rule test `testTappingTheCurrentStarKeepsTheRating`). Before 0.9 a tap on the current star took one star away.
- "Clear" (`ClearStarsButton`, id `stars-clear`, amber, small) beside the stars removes the rating (`StarRule.cleared` = 0 → saved as no stars). Shown only when there are stars. On "Stars and note" (`NotePage`; hint "Tap a star to change the rating. Clear removes the stars.") and on the Just finished card.

## 6.2 How it works = picture guide (0.9)
- `GuidePage` (id `guidePage`): the course link, one footnote, then `Guide.sections` (20 parts: 16 with a picture, 4 with lines only), then Signs in this app. Built in `GuideKit.swift`: `GuideSection(title, colour, picture, area, marks, lines)`, `GuideMark(n, x, y)` in points of the whole 402-pt iPhone screen, `GuideLine .n / .plain`, `GuidePicture` (circles placed from `area`), `GuideNumber` (black by day, white by night), `GuidePartView` (id `guide-part-<picture>`; picture 300 pt wide on a narrow screen, 260 pt beside the lines on iPad and Mac), capsule "Tap/Click to see it bigger" (id `guide-zoom-<picture>`), `GuideViewer` (id `guide-viewer`, picture up to 520 pt, circles 26 pt, Done `guide-viewer-done` = Escape on the Mac). iPhone: a sheet; iPad (regular width): full screen.
- Pictures: real iPhone 17 Pro simulator screenshots with `-sampleData`, by day and by night. `Tools/guide-shots.sh <simulator id> <folder>` (one own simulator, settles 30 s after each look switch), then `Tools/guide-pictures.py <folder>` cuts each part's `area` into `App/Resources/Assets.xcassets/guide-<name>.imageset` (day + dark appearance, JPEG 80 at 2 px a point).
- Each part: 2 to 6 lines of one sentence. Every detail of the old 45-part guide stands in chapter 20.
- New launch arguments for the pictures: `-show <word> -stars` (Stars and note open), `-search -query <words>` (words typed), `-settings -page guide` (How it works open), `-zoom <picture>` (with the guide: that part shown bigger).

## 7. Search
- Button `open-search`, field `search-field`. Matches title, author, series.
- Matching: every typed word must be found in title, author, series, the owner's note (0.3: notes) or his tags (0.6, 5.13). Results show each book with its stores ("do I already own it?"); wishes after owned books, marked "Wish".
- Other identifiers: `search-clear`, `search-done`, `search-hint`, `search-count`, `search-none`, `result-<book id>`.
- No match: "Not on your shelf" and a button to add the typed title (`search-add`).

## 8. Add a book
- Toolbar button `add-book` (Mac). On iPhone and iPad the plus is a menu `add-menu` with "Add a book" (`add-book`) and "Scan a barcode" (`open-scan`, see 8.1). Fields `add-title`, `add-author`; choice `add-where`: Wish list (default), Kindle, Kobo, Apple Books, Own file. Buttons `add-cancel`, `add-save`. Mac: Escape = Cancel.
- If the title is already owned, the page says so and names the store before saving.
- A book added by hand to a store is replaced by the store's own entry when the store's list later brings the same title.
- Other identifiers: `add-owned`, `add-title-missing`.

### 8.1 Scan a barcode (iPhone and iPad only, `scan-*`)
- Sheet "Scan a book" (`open-scan` opens it; Done `scan-done`). Camera `scan-camera` (VisionKit data scanner, EAN-13 only); when there is no camera: "No camera here. Type the number under the barcode." (`scan-nocamera`).
- A code from the camera counts only when it has 13 digits and starts with 978 or 979; the same code within 3 seconds is ignored.
- Typed number (`scan-number`, button `scan-lookup`): 10 or 13 digits (dashes and spaces ignored); otherwise "Type the 10 or 13 digits…" (`scan-number-short`). The check digit must be right (ISBN-10 or ISBN-13), otherwise nothing is found.
- Lookup (`ISBNLookup`, see 14.1): Open Library first, then (13 digits only) Apple Books (iTunes Lookup, Sweden). While looking: `scan-looking`.
- Outcome (`scan-result`): owned: "You own this" + cover, stores (`scan-owned`); a wish with that title: "Already on your wish list" (`scan-wished`); otherwise "Not on your shelf" (`scan-new`) with "Add to wish list" (`scan-add-wish`; then `scan-added`); number unknown: "This number is not in the book catalogue." (`scan-unknown`) with "Add by hand" (`scan-add-hand`).
- Not on the Mac: there the plus button only adds a book by hand.

## 9. Book page (`book-page`)
- Shows cover, title, author, series and number, language (0.5, changeable, see 5.7), each store, when bought.
- 0.5: "Add to Up next" / "Take off Up next" for an owned book not started (5.5); on a finished book the finishing day can be corrected (5.6).
- Gave up (`book-gave-up`, "Gave up on it"): shown when the status is Reading or the book is gave-up. It sets gave-up and status Reading by hand: the book leaves Reading now and Set aside and stands on Gave up. "Pick it up again" (`book-pick-up`) clears it (the book returns to Reading now or Set aside by the 90-day rule). Setting a status by hand clears the gave-up flag.
- Your stars and note (`book-note-edit`, `book-stars`, `book-note`, stars `star-1`…`star-5`): "Edit" opens a sheet "Stars and note" with star row, one text field `stars-note-text`, Cancel `stars-note-cancel` (Escape on the Mac) and Save `stars-note-save`. Stars 1 to 5 (tap a star to set it; tapping the same star keeps it (0.9); Clear (`stars-clear`) removes the rating); a note is one line of text (trimmed; empty = none). Read-only shelf: no Edit.
- Next in the series (`next-owned`, `next-missing`, `next-add-wish`): only when the book has a series and a whole number. `nextInSeries`: (1) an owned book of the same series (plain name) with number +1 → cover, "Book n: title", "On your shelf · not read/reading/finished", tap opens it; (2) else the catalogue's volume n+1 → "Book n: title" + "Not on your shelf." + "Add to wish list" (author of this book); (3) else, if the catalogue knows the total: n+1 ≤ total gives "Book n" only, beyond the total gives nothing; (4) else, with no catalogue knowledge, "Book n" only when a later book is on the shelf. After adding: "Added to your wish list."
- Wish: "Where to buy" (`price-apple`, `price-apple-none`, `price-kobo`, `price-kindle`): see 11.
- 0.6: author and series line are buttons (5.11, 5.12); "<n> % read" (5.19); parts Tags (5.13), Reading notes (5.16), What it is about (5.18); `book-correct` at the bottom (5.17). Order of the parts: status, gave up, Up next, finished day, language, stars and note, tags, reading notes, what it is about, next in the series, where to buy, copies, sending, correct, remove.
- Reading status: Not read, Reading, Finished (`status-unread`, `status-reading`, `status-finished`). First taken from the store (Apple Books and Kobo report progress; Kindle does not); once set by hand, the choice stays.
- Open per store (`open-<store>`): starts that store's app at the book. If it cannot jump to the book, it opens the store's app. Known to work: Kindle on the Mac. NOT proven: Apple Books, Kobo, all opening on iPhone and iPad.
- 0.8: "Put away" (5.28) and "Same book as another..." (5.29) on an owned book; collection tags (5.27).
- Remove from shelf (`book-remove`, asks first): for wishes, books added by hand, Kindle books. Not shown for Apple Books or Kobo books (they would return at the next read).

## 10. Lock-free books and sending
- A book is lock-free only when the app is sure: own files. A store book is never marked lock-free in 0.1, even if sold without a lock.
- Own EPUB books that Apple Books keeps as a folder (0.5, `EPUBPacker`): "Send to Kobo" and "Send to Kindle" on the Mac first pack the folder into one proper `.epub` file (the `mimetype` entry first, stored; the rest compressed), then send that file. Apple's own extra files (names starting with `iTunes`) and hidden files (names starting with a dot) are left out. The folder is only read, never changed. Before 0.5 the app refused such a book ("opened-up folder").
- Send buttons, Mac only in 0.1:
  - "Open in Apple Books" (`send-apple`)
  - "Send to Kobo" (`send-kobo`): copies the file into the Dropbox folder Apps › Rakuten Kobo; a Kobo Libra Colour picks it up over Wi-Fi.
  - "Send to Kindle" (`send-kindle`): puts a copy in Downloads and opens Amazon's Send to Kindle page, where the file is chosen.
- iPhone and iPad: the page says sending is done on the Mac.
- Sending is NOT proven end to end.

## 11. Wish list
- A wished book that later appears in a store's list moves from the Wish list to the shelf by itself.
- Where to buy (wish page): asks Apple Books once when the page opens (title + author, Sweden, ebooks, `PriceLookup.apple`): the best-ranked edition of the same book that is not free; a free edition only when no other; shows "Apple Books · <price as Apple formats it, SEK>" as a link to the book. No answer: "Apple Books shows no price for this title in Sweden." Not asked in `-sampleData`.
- "Look on Kobo" opens kobo.com/se/en/search and "Look on Kindle" opens amazon.com Kindle-books search (his Kindle account is on amazon.com) (digital-text), each in the browser with title + author typed in. Kobo and Kindle do not let an app read prices, so none is shown.

## 12. Settings
- 0.8: "Choose your shelves" is now "Main screen and shelves" (5.31); new line "Put away · N" (`settings-putaway`, 5.28).
- How it works (0.8.2): its first line, `guide-course` ("Course: learn it with a practice screen"), opens https://claude.ai/artifact/JD2od3Mi35gxhsLJpxggu3 in the browser.
- Button `settingsButton`. Items: How it works (`howItWorks`), What's new (`whatsNew`), the lists (section 3), "Save the shelf as a list" (0.5, see 5.9), 0.6 section "Your shelf": `settings-shelves` (5.14), `settings-kinds` (5.16), `settings-changes` (5.15); version line (`versionLine`, e.g. "AMS Reading Companion 0.3 (n)"), Done (`settingsDone`). Also `refresh-lists`, `import-kindle-file`, `import-file-note`, `lists-help`, `cloud-off`, `howItWorks` page `guidePage`, `whatsNew` page `newsPage`.

## 13. Data and safety
- The shelf is one file in the app's iCloud Drive folder, shared by Mac, iPhone, iPad.
- Own choices (status, wishes) merge per book; the newer change wins.
- A safety copy per device once a day, 14 days back.
- File format: `format` in the shelf file. 0.1 and 0.2 write 1; 0.3 writes 2 (adds per book `rating`, `note`, `gaveUp`; and a `series` table). A version that finds a higher format than it knows shows the shelf but changes nothing (read-only banner `newer-note`; no save, no import, no edit buttons). So a device on 0.2 meeting a format 2 file is read-only until updated. 0.3 reads format 1 files and raises them to 2 on its first change.
- 0.5 writes format 3. New data: per book `language`, `languageByHand`, `finished` (the finishing day); top level `upNext` (list of book ids) with `upNextChanged`, and `goals` (year → count) with `goalsChanged`; per series `byHand` (the total was typed by the owner). A device on 0.4 meeting a format 3 file is read-only until updated to 0.5. 0.5 reads older files and raises them to 3 on its first change. Merging: the Up next list and the goals each win whole by their own change time; the format of a merged file is the higher of the two.
- 0.6 writes format 4. New data: per book `tags`, `about`, `aboutChecked`, `detailsByHand`; top level `notes`, `noteKinds` with `noteKindsChanged`, `savedFilters`, `shelfOrder`, `hiddenShelves` with `shelvesChanged`, `changes`. A device on 0.5 meeting a format 4 file is read-only until updated to 0.6. 0.6 reads older files and raises them to 4 on its first change. Merging: notes and kept filters one by one by their `changed` (a removed one stays as a marker); the kinds list wins whole by `noteKindsChanged`; the order and the hidden shelves win whole by `shelvesChanged`; `changes` are put together by id (newest 40); a book's `about` and `aboutChecked` are carried across without being a change.
- 0.8 writes format 5 (was 4). New data: per book the put-away mark; per copy the stores' collections; per note "done"; top level the list of main-screen parts that are switched off. A device on 0.7 meeting a format 5 file is read-only until updated to 0.8.
- Fields it does not know in an entry make that entry skipped, not the whole file.
- Nothing about the owner's list is sent anywhere. What is sent is in 14.1. His notes, tags and kept shelves are never sent.

### 13.1 Shelf index and wishes for the Share extension
- Two files in the App Group `group.com.schabbauer.AMSReadingCompanion` (iPhone and iPad only): `shelf-index.json` (the app writes, for every shown book: title, author, store names, wish flag; refreshed when the app comes forward and after each save) and `pending-wishes.json` (the extension writes title, author; the app reads it when it comes forward, adds each as a wish and empties it).

## 14. Share check (iPhone and iPad only, extension "AMS Reading")
- Appears in the Share sheet for a web page, a web address or text (Safari). The extension reads the page's title, else the shared text, else the last words of the address.
- Matching (`ShareMatch.find`): the book title is cut out of the page title (`likelyTitle`); a shelf book matches only when its plain title key (no subtitle, accents, capitals, leading "The") EQUALS the key of that cut-out title, so "Dune" does not match a page about "Dune Messiah". Only when no title can be cut out, the fallback applies: the key's words appear in the page title in order, and a key with fewer than 5 letters needs the author's last name on the page too. Order: author found first, then longest title, then shelf order. With only a web address, the path parts book, books, dp, gp, product, ebook, en, se, us and any part with a digit are dropped.
- Matched: owned books under "You own this" (`share-owned`) with title, author and "in <stores>"; wishes under "Already on your wish list" (`share-wished`), never under "You own this". Then only Done (`share-done`). No index yet: "Open AMS Reading once on this device, then try again." (`share-no-index`).
- No match: "Not on your shelf" (`share-none`) with title (`share-title`) and author (`share-author`) guessed from the page title (Amazon, Apple Books and "Title by Author" forms; "Vale, Una" becomes "Una Vale"), both editable, a full-colour "Save to wish list" (`share-add-wish`) and a plain "Cancel" (`share-cancel`, adds nothing). The wish is queued in `pending-wishes.json` and lands on the shelf when the app is next opened. If the shared item has not arrived after 3 seconds, this state shows with empty fields.
- Not on the Mac. NOT yet tried on a real iPhone.

## 14.0 Home Screen widget "Reading" (0.5, iPhone and iPad only; `Widget/ReadingWidget.swift`)
- Small: the book being read now. Medium: up to 2 Reading-now books and one "What next?" suggestion with its reason.
- A tap opens that book's page (`amsreading://book/<id>`).
- Refresh: when the shelf changes, and at least every 6 hours (timeline policy). The widget fetches the covers itself; a book without a cover shows the same coloured title tile as the app. No data yet: "Open AMS Reading once to fill this."
- How the widget gets its books: the app writes a small snapshot (at most 3 Reading-now books and one suggestion: id, title, author, cover address) into the device's keychain, in the app's own keychain group `D24ENP83QQ.com.schabbauer.AMSReadingCompanion`; the widget is let into that group (`Widget/Widget.entitlements`) and reads it. Only written when it changed. Nothing leaves the device. (Not an App Group: a new one must be registered by hand at Apple; the keychain group needs no registration.)
- Not on the Mac.
- Not proven on a real device yet (17 Nov 2026): seen only as pictures of its views.

## 14.0.1 Device search (0.5, iPhone, iPad and Mac; `SpotlightIndex`)
- The books are put into the device's own search index (title, author). A result says "You own this · <stores>" (e.g. "Kobo, Kindle") or "On your wish list"; a tap opens that book's page.
- The index lives on the device only; nothing is sent anywhere.

## 14.1 Lookups in public catalogues (`ReadingCore/Lookups`)
All requests: 8 seconds time limit; an error or any doubt gives "nothing", never a failure on screen. Only title and author (or the barcode number) are sent; never the owner's list. Not run in `-sampleData`.
- Cover by title (`CoverLookup`): for a book with no cover address and no Apple Books number (Kindle books from a list file, books added by hand, wishes). Asks Apple Books (iTunes Search, Sweden, ebooks, 10 hits) first, then Open Library (search by title and author, needs a cover). Takes the first hit that is the same book (same title key; author last name equal or one unknown). Asked once per book and device (remembered in `coverTriedByTitle`); the answer is stored on the book, so every device gets it. Nothing fits: the coloured title tile stays. Apple Books books ask Apple by their own number (since 0.1).
- Series (`SeriesLookup`): Wikidata's public query service, one request per series. Finds a book the owner has by its title in English, Swedish or German and the author's last name (as written, with accents), follows "part of the series" and lists every book of that series by the same author with its number; volume titles come back in the language the title was found in, else English. A series whose name matches the one on the shelf (ignoring words like series, trilogy, saga, the) wins; when the catalogue files the book under exactly one series, that one is taken even under another name; a number given to two different books makes that series untrusted. A catalogue that could not be reached is not remembered as "unknown": the pass stops and tries again at the next start; a real answer (also "unknown") is kept 60 days. All answers of one pass are stored in one change. Real shelf, 17 Nov 2026: 3 of 11 series known (Fjällbacka 12, Millennium 3, Utvandrarserien 4); publishers' collections are not known. Limits: Wikidata does not know every series or number; then the app keeps "<n> owned". Asked once per series with 2 or more owned books, again after 60 days (also after an empty answer), at most 40 series per start, 0.4 s apart. Stored in the shelf file.
- Barcode (`ISBNLookup`): Open Library (`isbn:<number>`), then Apple Books (iTunes Lookup, 13 digits only, Sweden). Gives title, author, cover. Many books are known; some are not ("This number is not in the book catalogue.").
- Price (`PriceLookup`): Apple Books only (iTunes Search, Sweden). Kobo and Kindle give only search links.
- What a book is about (`AboutLookup`, 0.6): see 5.18. Title and author only.
- Library check (`LIBRIS`, 0.7): see 5.25. Title and the author's last name only (the app holds no ISBN for a wish; the lookup can take one). LIBRIS's open search (`xsearch`) gives no holdings: the app says in which forms Swedish libraries list the title, never which library. Asked when the wish's page opens; the answer is kept while the app is open; "could not reach" is never kept. Identifiers: `library-found`, `library-none`, `library-unreachable`, `library-open`. Other 0.7 identifiers: `finished-card`, `finished-save`, `finished-skip`, `quote-of-day`, `notes-search`, `notes-send-shown`, `notes-none-found`, `wall-toggle`, `cover-wall`, `book-pair`; shelf id `pairs` (colour olive).
- Catalogues named: Apple Books (itunes.apple.com), Open Library (openlibrary.org, covers.openlibrary.org), Wikidata (query.wikidata.org), Kobo (kobo.com, link only), Amazon (amazon.com, link only).

## 15. Launch arguments (pictures and screen tests)
- `-sampleData`: made-up books, nothing read, nothing saved, no lookups.
- `-search`, `-add`, `-scan`, `-settings`: open that sheet at start.
- `-show <title word>`: start on the page of the first book whose title begins with that word (a book id also works).
- `-shelf <id>`: start on that shelf's page (`reading`, `unread`, `aside`, `twice`, `gaveup`, `wish`, …).
- 0.6: `-filter` starts on the page "All books" (5.10); `-notes` the notebook; `-newnote` a new note for the book being read; `-page author|series|results|changes` starts on that page (author: the book being read, else the first owned; series: the first owned book that has one; results: the first kept filter); `-page shelves|kinds` with `-settings` opens Choose your shelves or Kinds of notes (the word is what is looked for among the arguments); `-show <word> -tags` and `-show <word> -correct` open the tags or the correction of that book.
- 0.8: `-authors` opens Your reading on Authors; `-settings -page putaway` opens the put-away page.
- 0.9: `-stars`, `-query <words>`, `-page guide`, `-zoom <picture>`, `-signs` (see 6.2). On the Mac put `-page guide` BEFORE `-settings` (a flag-only argument swallows the next one; the bare word left over opens no window).
- Flag-only arguments (`-sampleData`, `-search`, `-add`, `-scan`, `-settings`, `-filter`, `-notes`, `-newnote`, `-tags`, `-correct`) must come last, after any argument that takes a value.

## 16. Look
- Hand-drawn icons, compact, colourful headings, full-colour main buttons, day and night.

## 17. Not proven yet
- Kobo list against the real Kobo library.
- Share check on a real iPhone.
- Camera scan on a real iPhone.
- The wide layout on a real iPad.
- Open buttons on iPhone (Apple Books, Kobo; and all opening on iPhone and iPad).
- Sending lock-free books (Open in Apple Books, Send to Kobo, Send to Kindle) end to end.
- 0.6, on a real device: Speak (microphone and speech), Photo of the page (camera; on the Mac a picture file), sharing a note to another app (for example PARAGON), the description lookup on the owner's real books.

- 0.7, on a real device: the library check on the owner's real wish list, the cover wall on an iPad.
- 0.8, on a real device: the collections from the owner's real Apple Books and Kobo; joining two real books. Still open from 0.7: the library check on a real wish, the cover wall on an iPad.

## 18. Later
- Highlights.
- Sending from iPhone.
- Lock-free marks for store books.
- Kobo and Kindle prices (the stores do not let an app read them).

## 19. Version history
- 0.10 (16 Dec 2026): no teal, no mint. One colour, one meaning: lime = lock-free (mark, shelf, guide part); gold = Thought notes; wine = PDFs bar (Numbers › By kind); navy = By language heading and bars; violet = tags (book page heading, Edit, chips, store-collection dot, add-tag pages); plum = New on the shelf; cover tile teal-green (0.13, 0.50, 0.42) → brick red (0.50, 0.24, 0.26). Theme: `teal` and `mint` left the palette; `Theme.legacy` shows a saved "teal" as gold and "mint" as plum. Signs in this app: 22 (new: violet dot = tag from a shop's collection). Guide pictures shelves, book, notes, newnote, (year) retaken. File format unchanged (5).
- 0.9 (15 Dec 2026): stars — the tapped star is the rating, also the current one; "Clear" removes stars. Store signs with letters (A, Ko, Ki, F) instead of colour-only dots, own file slate; key line on the main screen. How it works = picture guide (45 paragraph parts → 20 parts, 16 pictures day + night) + Signs in this app (21). Old guide text → chapter 20.
- 0.1 (17 Nov 2026): first version.
- 0.2 (17 Nov 2026): fix. Built-in Kindle entries left out (16 entries became 2); samples and built-in items marked later leave the shelf; honest Kindle count in Settings.
- 0.3 (17 Nov 2026): What next? card; shelves Set aside (72 started books leave Not read yet), Bought twice (7), Gave up; own stars and note; Next in the series; series note "3 of 7" from a public catalogue; covers by title and author; sort and filter on a shelf page; Share check and barcode scan (iPhone and iPad); wish-list prices; Kindle list from Amazon's page saved as PDF; no second copy of a store from a repeated list file; file format 2.
- 0.6 (18 Nov 2026): the big filter (funnel button opens the page "All books" with menus above the books: Store, Kind, Language, Status, More = Your stars, Bought, Finished, Tags, Lock-free; ticks, books change at once, Clear, Keep); filters kept as shelves of his own; author's page and series' page (missing part to the wish list); his own tags (book page, search, filter); Choose your shelves (show, hide, order); Surprise me on What next?; progress bar on covers and "n % read"; correct title, author, series of a book; what a book is about (Apple Books, Open Library); What changed (last 40 reads of the stores' lists); reading notes (kinds of his own; Type, Speak, Photo of the page; notebook; Share a note, send all notes of a book as one page); file format 4 (a device on 0.5 is read-only).
- 0.7 (18 Nov 2026): search in the notebook; quote of the day; "Just finished" card (stars and a few words); "Send these" in the notebook; shelf Read + listen; cover wall; library check (LIBRIS) on a wish-list book; the tour now covers 0.4 to 0.7. The shelf file stays at format 4; nothing new is stored in it.
- 0.8.1 (1 Dec 2026): on the Mac the app's file is named "AMS Reading Companion.app" (build setting PRODUCT_NAME, with spaces); the module and executable keep the joined name AMSReadingCompanion; bundle id, data, settings and the iPhone name are unchanged. What's new has a 0.8.1 entry.
- 0.8 (18 Nov 2026): shelves New on the shelf and Waiting longest; Authors as third part of Your reading; the stores' collections (Apple Books, Kobo) as tags; Put away; Join two books; Select several books (Tag, Status, Up next, Put away); Main screen and shelves (five switches); To do tick boxes; library check on a series' page. Shelf file format 5.
- Look picks (18 Nov 2026): the owner chose look 2 "menus above the books" for the big filter and look 4 "one notebook" (the pen at the right end of the "Reading notes" line, not in the top bar) from one numbered picture.
- 0.5 (17 Nov 2026): Up next list (button on the book page, shelf under Reading now, Change order, first in What next?); Your reading (Year with goals and finishing days, Numbers); language of every book with a careful title guess, set by hand, filter on a shelf page; Home Screen widget "Reading" (iPhone, iPad); device search finds the books; own EPUB folders packed into one .epub when sent from the Mac; series length by hand; Save the shelf as a list (PDF, Table); file format 3 (a device on 0.4 is read-only); the app's code is public on GitHub with automatic tests on every change (no real titles; sample and tests use made-up books).
- 0.4 (17 Nov 2026): wide layout on iPad and Mac (window 760 points or more): shelves on the left, the chosen book's page on the right (38 % of the width, 340 to 440 points); narrow windows and iPhone unchanged; identifiers `book-pane`, `book-pane-empty`; no data change.

## 20. Every detail of the old How it works (moved here from the app in 0.9)

In 0.9 How it works became a picture guide: one real screen picture per part (day and night) and a few one-sentence lines. Every detail the app used to explain in paragraphs stands here, unchanged, part by part. Where it says “this version”, it means the version named in the line.

### 20.1 What this app is

- AMS Reading Companion is one shelf for every book you have in three stores: Rakuten Kobo, Apple Books and Amazon Kindle. Your own files (EPUB and PDF) stand on it too.
- It shows what you own and where. It stops you buying a book twice. It helps you move books that have no lock.
- It never takes a store's lock off a book. A locked book still opens only in its own store's app or reader.
- On the shelf: bought ebooks, audiobooks and your own files. Free samples are left out.

### 20.2 Where the lists come from

- The Mac collects the lists. It does so each time the app opens there, and when you press Refresh in Settings.
- iPhone and iPad cannot read the stores. They show the same shelf through iCloud.
- So after you buy a book, open the store's app on the Mac once so that it syncs. Then open AMS Reading Companion on the Mac.
- Settings shows for each store how many books were found and when.

### 20.3 Apple Books

- The whole list is read from the Books app on your Mac: ebooks, audiobooks and PDFs.
- This list is the truth. A book that leaves it leaves your shelf at the next read.
- If the list comes back empty (for example when you are signed out), nothing is removed.

### 20.4 Kobo

- The whole list is read from Kobo's app on your Mac. Sign in there once and let it sync.
- This list is the truth too. A book that leaves it leaves your shelf at the next read. An empty list removes nothing.
- This part has not yet been checked against your real Kobo list.

### 20.5 Kindle

- The Kindle app on the Mac keeps only a small list from its latest sync, not your whole library. Built-in dictionaries and entries without a purchase day are left out. On 17 November 2026 that left 1 book: the one you bought. So Kindle books come in three ways.
- One: new purchases are picked up from the Kindle app on the Mac after it has synced.
- Two: a one-time list of your whole Kindle library. Take it in under Settings › Import Kindle list. It can be a CSV or JSON file with title, author and Amazon's book number for each book.
- Three: by hand with Add a book.
- The list file can now be Amazon's page saved as a PDF. Amazon does not let a helper read the page, so you do it in your own browser: sign in at Amazon, open “Manage Your Content and Devices” and choose Books. Sort by Acquired. Save the page as a PDF (print, then Save as PDF). In AMS Reading Companion open Settings › Import Kindle list and pick that PDF.
- Amazon shows only part of your list on a page, for example 25 of 33 books. The app tells you so. Go to Amazon's next page, save it as a PDF too and import it. Books that Amazon marks READ come in as Finished. A book that is already on your shelf with the same title is not added a second time.
- Kindle books are never removed by themselves, because the Mac's Kindle list is never complete. The one exception: if a store's list later marks a book on your shelf as a free sample or a built-in item, it leaves the shelf at the next read. You can also remove a book yourself on its page.

### 20.6 One book, several stores

- The same title and author in two stores is one book with two store marks.
- Matching ignores capital letters, accents, a subtitle after a colon and a leading “The”. “Herbert, Frank” counts as “Frank Herbert”.
- When you own the same kind twice (two ebooks, or two audiobooks) the book says “Owned twice”.
- An ebook and its audiobook are not “twice”.

### 20.7 The shelves

- The main screen is a stack of shelves. Each has a heading in its own colour and a row of covers that scrolls sideways. A book can stand on several shelves. Empty shelves are left out, except the Wish list.
- The usual order from the top: Reading now, Up next, New on the shelf, your own shelves (see The big filter), Not read yet, Waiting longest, each series, Set aside, Lock-free, Audiobooks, Bought twice, Read + listen, Finished, Gave up, Wish list. You can hide shelves and change the order (see Main screen and shelves).
- Reading now (purple): the books you opened lately. A book you set to Reading yourself always stays here.
- Up next (indigo): the books you chose to read next, in your order, with the count, for example “Up next · 3”. See Up next.
- New on the shelf (plum): the books you own that you bought in the last 30 days, the newest first. When the day you bought a book is not known, the day the app first saw it counts instead. A book you put away is not here.
- Not read yet (red): newest purchase first, with the count, for example “Not read yet · 84”. Books you started are not here any more.
- Waiting longest (rust): books you have not started and never opened, bought a year or more ago. The longest wait comes first, and the shelf shows at most 20 books.
- One shelf for each series of which you own two books or more (green), in series order. The note says “3 of 7 · missing 2 and 4” when a public book catalogue knows how long the series is. When it does not, the note says “3 owned · missing 2”, and gaps are then known only below the highest number you own. You can also type the length yourself (see Series length by hand).
- Set aside (brown): books you started but have not opened in the 90 days before your latest reading. Before, they stood under Not read yet. Reading now and Set aside never hold the same book.
- Lock-free (lime). Audiobooks (amber).
- Bought twice (pink): every book you own to read, or to listen to, in two stores, for example Kindle and Apple Books. Your own files do not count.
- Read + listen: the titles you own both to read (an ebook or your own file) and to listen to (an audiobook), in whatever stores. This is not the same as Bought twice: there the same kind stands in two stores. Here the two kinds are different. A book's page says “You own this to read and to listen to”.
- Finished (grey): most recent first. Gave up (grey): books you started and gave up on. Wish list (blue): shown even when empty, unless you hide it.
- Your own shelves (sea blue) are filters you kept. Each shows its name and how many books fit, for example “Summer reads · 12”.
- A started book carries a thin bar along the bottom of its cover that shows how far you have read. It is there only for a book that is Reading now or Set aside, and only when the store reports the progress (Apple Books and Kobo do, Kindle does not). The Mac reads it with the lists.
- Tap a shelf's heading to see all its books in a grid. There you can narrow the books down and put them in another order (see Sort and filter). On a series shelf’s page, “All parts” opens the series’ page (see The series’ page). On a shelf of your own, “Change” changes the filter behind it. “Select” changes several books at once (see Change several at once).
- On iPhone, a tap on a cover opens the book's page and Back returns to the shelves. On iPad and Mac with a wide window the book shows beside the shelves (see On iPad and Mac).

### 20.8 Quote of the day

- Under the “Reading notes” line on the main screen stands one of your own notes of the kind Quote, with the book it comes from.
- It is the same quote all day. The next day shows the next quote, in turn, so every quote gets its day.
- Tap it to open the note. When you have written no quote, there is no line.

### 20.9 Just finished

- When a book became Finished within the last 14 days and has no stars yet, a card stands on top of the main screen: “Just finished · title. How was it?”.
- It has five stars, one line for a few words, “Save” and “Not now”. The stars and the words are saved as the book's “Stars and note”, the same as on the book's page (see Your stars and note).
- “Not now” is remembered on that device only. Giving stars to the book, on any device, ends the question on all of them.
- Only one card shows at a time, for the book you finished last.

### 20.10 Cover wall

- On a shelf's page, and on the page “All books” of the big filter, one small button in the top bar switches between the list and a wall.
- The wall is a full grid of covers with no words. Tap a cover to open the book.
- The device remembers your choice. It is one switch for all shelves.

### 20.11 On iPad and Mac

- When the window is wide (760 points or more), the screen has two parts side by side. Left: the shelves, with the What next? card, the coloured headings, the rows of covers and the buttons at the top (including the button for Your reading). On the Mac the filter button is among the buttons in the top bar; on iPad and iPhone it stands at the top left. The pen for a new note stands on the “Reading notes” line. Right: the page of the book you tapped.
- Tap a cover and the right part shows that book. Tap another cover and it changes. The chosen cover has a purple frame. You never leave the shelves.
- When the app opens, the first book of Reading now is shown on the right. If there is none, the right part says “Tap a cover and the book shows here.”
- Tap a shelf's heading and that shelf's page (the grid with sort and filter) opens on the left. A tap on a cover there also shows the book on the right. “Next in the series” on the right shows the next book on the right.
- A narrow window (under 760 points, such as a small Mac window or an iPad in a narrow split) works like the iPhone: a tap on a cover opens the book's page, and Back returns.
- Search, Add a book, Scan, Settings and the notebook open as pages over the screen. The author’s page, the series’ page and the page “All books” (the big filter) open on the left, in the shelves’ own stack. A book you open from Search opens inside the Search page.

### 20.12 What next?

- A card above the shelves gives one idea for your next book. It looks at books you own and have not started.
- First ideas: the books on your Up next list, in your order. The first one says “First on your Up next list”. Then the next book of a series whose earlier book you finished, when you own it. Then your newest book. Then the ones that have waited longest, with the month you bought them.
- Tap the card to open the book. “Another” shows the next idea. The card is left out when there is no idea.
- “Surprise me” on the card picks a book by chance among the books you own and have not started. It says “A surprise from the books you have not started”. It does not show the same book twice in a row when there is another. Press “Another” to go back to the ideas.
- Under the card, when you have written reading notes, a line says “Reading notes · 7”. A tap opens the notebook (see Reading notes).
- The Home Screen widget “Reading” shows one of these ideas too (see The Home Screen widget).

### 20.13 Up next

- Up next is your own list of books to read next.
- On the page of a book you own and have not started, tap “Add to Up next”. The button then reads “Take off Up next”.
- The main screen has a shelf “Up next · 3” (indigo) right under Reading now. It is left out when the list is empty.
- Tap the shelf's heading to open its page. There “Change order” opens a page where you move books up or down or take them off. Cancel closes it without saving. Save keeps your order.
- What next? offers the Up next books first, in your order.
- A book you start or finish leaves the list by itself.
- The list travels between your devices. If two devices changed it, the newer list wins, whole. The two lists are not mixed.

### 20.14 Your reading

- A small button in the top bar of the main screen opens “Your reading”. It has three parts: “Year”, “Numbers” and “Authors”.
- Year: for each year a heading such as “2026 · 8 books”, and under it the books you finished that year, the latest first, with your stars and the day you finished them.
- “Set goal” asks how many books you want to finish this year. Then a line shows how you stand: “8 of 24 · 2 behind”, “ahead”, “on track”, or “goal reached”. A goal holds for the following years until you change it. Empty or 0 means no goal. Cancel closes without saving, Save keeps it.
- The finishing day: today when you mark a book Finished. When a store reports a book as finished, the day the store last saw it open. Books you finished before version 0.5 count on the day they were last opened. On a finished book's page you can correct the day.
- Finished books whose day nobody knows stand under “Day not known”.
- Numbers: how many books you own, how many wishes, how many are lock-free, how many you bought twice. Then bars by store, by kind (ebooks, audiobooks, PDFs), by reading status, by language, books bought per year and books finished per year. Last, your average stars.
- Authors: every author of your shelf, with how many of their books you own, have read, are reading, have not read, and wish for. A search field on top finds an author by name. “Most books” puts the authors with the most books first; “A to Z” puts them in order of name. Tap an author to open the author’s page. Two authors count as the same person when the last name and the first letter of the first name are the same.

### 20.15 Language

- Every book now carries its language. Apple Books and Kobo tell it for most books. Kindle does not.
- Where no store tells, the app makes a careful guess from the title. It guesses only Swedish, German or English, and only when it is sure. A title shorter than 12 letters gets no guess. The letter å means Swedish, the letter ß means German.
- A book's page shows “Language” and lets you change it. What you set by hand is never overwritten.
- On a shelf's page the sort and filter control has a choice “Language”. The Numbers part counts books for each language.

### 20.16 The Home Screen widget

- On iPhone and iPad you can add the widget “Reading” to the Home Screen. It is not on the Mac.
- Small: the book you are reading now. Medium: up to two books you are reading now and one “What next?” idea with its reason.
- A tap opens that book's page in the app.
- The widget refreshes when the shelf changes, and at least every 6 hours. It fetches the covers itself. A book without a cover shows the same coloured title tile as in the app.

### 20.17 Search from your device

- The search of your iPhone, iPad or Mac finds your books. Type a title or an author.
- The result says “You own this · Kobo, Kindle” (with your stores) or “On your wish list”. A tap opens the book's page in the app.
- The list the device searches is kept on the device only. Nothing is sent anywhere.

### 20.18 The dots and marks

- Under each cover stand small coloured dots for its stores: Kobo red-orange, Kindle blue, Apple Books grey, own file slate.
- An open-lock mark means the book has no lock. A headphones mark means an audiobook.
- A book without a cover picture shows a coloured tile with its title.
- Books that came without a cover (Kindle books from a list file, books you added by hand, wishes) get one if a public book catalogue knows it. The app asks once per book, by title and author. When nothing fits, the coloured title tile stays.

### 20.19 Search: do I own it?

- Tap the search button and type a title, an author, a series, a word from your own note or one of your tags.
- Each match shows the book with its stores. Use this before you buy.
- If nothing matches, the app says “Not on your shelf” and offers a button to add what you typed.

### 20.20 Add a book

- Tap the add button in the toolbar. On iPhone and iPad it offers “Add a book” and “Scan a barcode” (see Scan a barcode). On the Mac it adds a book by hand. Type the title and the author, and choose where the book is: Wish list (the usual choice), Kindle, Kobo, Apple Books or Own file.
- If you already own that title, the page tells you so and names the store before you save.
- Cancel closes the page without saving. On the Mac, Escape is Cancel.
- A book you added by hand to a store is replaced by the store's own entry when the store's list later brings the same title.

### 20.21 Scan a barcode

- On iPhone and iPad, tap the add button and choose “Scan a barcode”. The camera reads the barcode of a printed book. Or type the 10 or 13 digits under the barcode and tap Look up.
- The app asks public book catalogues which book the number belongs to. It then says “You own this” with the stores, “Already on your wish list”, or “Not on your shelf” with a button “Add to wish list”.
- If the catalogues do not know the number, the app says so and offers “Add by hand”. Many books are known; some are not.
- The camera has not been tried on a real iPhone yet. On the Mac there is no scanning: the add button adds a book by hand.

### 20.22 Share: do I own it?

- On iPhone and iPad, when you look at a book's page in Safari (a shop, Goodreads and so on), tap Share and choose AMS Reading.
- The app reads the page's title and compares it with your shelf. It says “You own this” with the store, or “Already on your wish list”, or “Not on your shelf”. In the last case it shows the title and the author it read from the page: correct them if needed, then press Save to wish list, or Cancel to add nothing.
- If it says to open AMS Reading once, do that and try again. The wish you add from Share arrives on your shelf the next time you open the app.
- The whole title must be the same: owning the first book of a series does not make the second one “owned”. A page title is not always clear, so an answer can still be wrong now and then.
- This is not on the Mac. It has not been tried on a real iPhone yet.

### 20.23 A book's page

- On iPhone, and in a narrow window, you reach this page with a tap on a cover. In a wide window on iPad or Mac it shows on the right, beside the shelves.
- The page shows the cover, the title, the author, the series and number, the language, each store the book is in, and when you bought it.
- Tap the author’s name to see every book of that author (see The author’s page). Tap the series line to see every part of the series (see The series’ page). This works on iPhone, iPad and Mac, but not on a book that you opened from Search.
- On a book you have started, the page says how far you have read, for example “42 % read”, when the store reports it.
- On a book you own and have not started, “Add to Up next” puts it on your Up next list. “Take off Up next” takes it off.
- “Language” shows the book's language and lets you change it. What you set by hand is kept.
- On a finished book you can correct the day you finished it.
- Reading status: Not read, Reading or Finished. It is first taken from the store: Apple Books and Kobo report your progress, Kindle does not. Once you set it by hand, your choice stays.
- On the page of a book you started, “Gave up on it” moves it from Set aside (or Reading now) to Gave up. “Pick it up again” brings it back.
- One Open button for each store starts that store's app at the book. If the app cannot jump to the book, it opens the store's app and you find the book there. Opening is known to work for Kindle on the Mac. Apple Books, Kobo and opening from iPhone or iPad have not been tried yet.
- Further down: your tags (see Tags), your reading notes (see Reading notes) and, when a catalogue knows it, what the book is about (see What it is about).
- A book you own to read and to listen to says “You own this to read and to listen to”.
- At the bottom, “Correct title, author or series” (see Correct a book).
- On a book you own, “Put away” (see Put a book away) and “Same book as another…” (see Join two books) stand near the bottom.
- Remove from shelf asks first. It is there for wishes, books you added by hand and Kindle books. An Apple Books or Kobo book would come back at the next read, so it has no remove button.

### 20.24 Your stars and note

- Every book's page has “Your stars and note”. Tap Edit to give 1 to 5 stars and write one line. Cancel closes without saving. Save keeps it.
- Search also finds words in your notes.
- This is the one line about the whole book. For notes while you read, with quotes, thoughts and pages, see Reading notes.

### 20.25 Next in the series

- When a book has a series and a number, its page says what comes next.
- If you own the next book, you see its cover and name, whether you have read it, and a tap opens it.
- If you do not own it but a public catalogue knows its name, you see the name and a button “Add to wish list”.
- If nothing is known but the number, you see “Book 4” and that it is not on your shelf. The last book of a series has no “next”.

### 20.26 Sort and filter

- Tap a shelf's heading. At the top of the grid are small menus: one store (or all), to read or to listen (or both), one language (or all), and the order: shelf order, by title, by author, newest first.
- A line such as “Showing 12 of 340.” tells you how many books fit. The menus start again each time you open a shelf.
- To narrow down the whole shelf at once, use the funnel button on the main screen (see The big filter).

### 20.27 The big filter and your own shelves

- The funnel button on the main screen opens the page “All books” at once: every book of your shelf as covers, and above them one row of small menus. The button stands at the top left on iPhone and iPad, and in the top bar on the Mac. On a wide screen the page shows on the left, where the shelves are.
- The menus are Store, Kind, Language, Status and More. More holds Your stars, Bought, Finished, Tags and Lock-free, each as a small menu inside. A menu lists only what you have: a store or kind with no book is left out, Tags appears when you have tags, and Lock-free when you have a lock-free book.
- Each choice is a tick in its menu, and you can tick several. On iPhone and iPad the menu stays open while you tick; on the Mac it closes after each tick. The books below change at once. There is no “Show” button.
- Inside one group, one tick is enough: Kobo and Kindle means a book in Kobo or in Kindle. Across groups, all must fit: Kobo and To read means a book that is in Kobo and is an ebook. A menu with nothing ticked does not narrow.
- A menu with nothing ticked is an outline with the group’s name. With a tick it is full colour and shows the choice: “Kobo”, or “Kobo +1” when more are ticked. More shows “More · 2”.
- Kind offers To read, To listen and PDF. Your stars offers “3 or more”, “4 or more”, “5” and “None yet”, one at a time. Bought offers your three latest years and “Earlier”. Finished offers your five latest years.
- Status has Not read, Reading, Set aside, Finished, Gave up and Wish. Wishes only come along when you tick Wish. Without it the page shows the books you own.
- Under the menus a line counts the books: “42 of 469 books”. With Wish ticked it says “42 books”. When none fits it says “No book fits.” “Clear” stands at the end of the menu row once something is ticked, and empties all ticks.
- “Keep” in the top bar (once something is ticked) makes the choices a shelf of your own. It asks for a name (Cancel or Save). Then a line says the shelf is kept, and the shelf (sea blue) stands on the main screen, near the top. It is always up to date: a new book that fits comes in by itself.
- On the page of a shelf of your own, “Change” opens the sheet “Change shelf”: the name, the same row of menus, and a line such as “5 books fit”. Cancel closes it, Save keeps your changes. “Remove this shelf” asks first. The books stay on your shelf; only the shelf goes.
- When no book fits a shelf of yours now, it says so. You can hide it or move it like any shelf (see Choose your shelves).

### 20.28 Tags

- Tags are your own words for a book, for example “travel” or “to give away”.
- On a book’s page, “Add” (later “Edit”) under Tags opens a page. Tap a tag you already use to put it on this book, or type a new one and press Add. Cancel closes without saving. Save keeps the tags.
- A tag has at most 30 letters. Two spellings that differ only in capital letters or accents are one tag.
- Tap a tag on a book’s page to see every book that carries it. The page “All books” opens with that tag ticked.
- Search finds tags. The big filter has them under More › Tags.
- Your collections in Apple Books and your shelves in Kobo also show as tags on a book. The Mac reads them together with the book lists. The stores’ own ones, such as Books, Audiobooks, Finished and Want to Read, are left out. They work in the big filter and in the search like your own tags.
- You cannot remove these tags in the app. Change them in Apple Books or Kobo. The tag page lists them apart, under the words “These come from your collections in Apple Books or Kobo. Change them there.”

### 20.29 Reading notes

- Reading notes are for what you meet while you read: a quote, a thought, a to do, a word to look up. They are not the same as “Your stars and note”, the one line about the whole book.
- The pen button at the right end of the “Reading notes” line on the main screen (under What next?) starts a note for the book you are reading now. If you read no book, it takes the first book on your Up next list, or else your first book. You can change the book on the note’s page by tapping its line. If there is no book at all, the pen opens the notebook.
- The note’s page has the kinds on top: Quote, Thought, To do and Word to look up, with a small coloured dot each. Choose one. “Your own…” opens the kinds (see below). Then write.
- Three ways to write. Type: tap in the field and type. Speak: the device asks once for the microphone and for speech. Then speak, and press Stop. It listens in the book’s language (Swedish, German or English) or in the device’s own language, and does it on the device itself where it can. Photo of the page: on iPhone and iPad the camera takes a picture of the page; on the Mac you choose a picture file. The app reads the lines. You tick the ones to keep (“All” and “None” help), and “Use 3 lines” puts them in the note. With nothing ticked it uses all lines.
- A field “Page (if you like)” takes a page or a place, for example 41 or “chapter 3”. A note can have words and a page, and you can mix typing, speaking and photos in one note.
- Cancel closes without saving. Save keeps the note.
- Your notes show on the book’s page under “Reading notes · 3”, with “New note”. They also stand in the notebook: tap the line “Reading notes · 7” under What next? on the main screen. It holds every note, the newest first. The kinds on top (with how many notes each) narrow it down; “All” shows all again. “New note” starts one.
- Tap a note to change it, share it or remove it. Remove note asks first. You can also move a note to another book there.
- The notebook has a search field on top. It finds the notes that hold every word you type: in the note itself, in its page, in its kind's name, or in the title or author of its book. Capital letters and accents do not matter. The search works together with the kinds on top (All, Quote, Thought, To do, Word to look up and your own).
- “Send these” in the notebook sends exactly the notes that show, after the search and the kind, as one tidy page, book by book. Each note has its kind in front and its page. It goes out by Share to any app, for example PARAGON.
- Share sends one note to any app, for example PARAGON. A quote goes in quotation marks, and below it stands the kind, the book, the author and the page.
- “Send all notes as one page” at the bottom of a book’s notes sends every note of that book as one tidy page, kind by kind, the oldest first. Quotes stand as quotes. A notes app shows the headings as headings.
- Your own kinds: Settings › Kinds of notes, or “Your own…” on the note’s page. There you add a kind with its name, rename any kind by typing over its name, or remove it with the red mark (it asks first). The four start kinds can be renamed or removed too. The notes of a removed kind stay and stand under “Other”. The last kind that is left cannot be removed, because a note needs a kind.
- A note of the kind To do has a tick box. Tap it to tick the to do off, and tap it again to open it again. The note stays; a ticked one is struck through. The note’s page has a switch “Done” for the same. The “Reading notes” line on the main screen says how many to dos are open, for example “2 to do”. The To do chip in the notebook counts the open ones.
- When a book leaves your shelf, its notes are hidden with it.
- Not yet tried on a real device: Speak, Photo of the page, and sharing a note to another app.

### 20.30 The author’s page

- On a book’s page, tap the author’s name. The page shows all the books of that author that you own, and the ones on your wish list. A line says how many: for example “5 books · 4 on your shelf · 1 wished · 2 finished”.
- Books in a series come first, in the series’ order, then the others by title. Wishes stand last, under “Wish list”.
- Each row has the cover, the title, the series and number, the status and the store marks. A tap opens the book. Back returns.

### 20.31 The series’ page

- On a book’s page, tap the series line. Or, on a series shelf’s page, tap “All parts”. The page shows every part of the series in order, with its number.
- Owned parts show their status (Not read, Reading, Finished) and a tick. Wished parts say “On your wish list”. Missing parts show the name a public catalogue knows, or “Title not known”.
- A line on top counts them: “3 of 7 owned · 1 finished · 1 wished · 3 missing”.
- A missing part has a button “Wish”. One tap puts it on your wish list, in its place in the series. When nobody knows its title, it is wished as, for example, “Harbour Tales 3”.
- Each missing or wished part that has a title also has “At the library?”. It is the same check as on a wish (see At the library?).
- How long the series is comes from what a catalogue knows, or from the length you typed. “Set length” is on this page too (see Series length by hand). When neither is known, the page goes as far as the highest number you have.

### 20.32 Main screen and shelves

- Settings › Main screen and shelves (it was called “Choose your shelves”) starts with five switches for the parts of the main screen: the Just finished card, the What next? card, the Reading notes line, the Quote of the day and the What changed line. Switch off what you do not want to see. Before, these parts were always there.
- Below the switches it lists every shelf of the main screen, with how many books it has now (“empty now” when none).
- Tap the mark in front of a shelf to show it or hide it. The arrows move a shelf up or down. All series shelves move together as one line, “Series”.
- “Back to the usual order” shows every shelf again in the order of the start. Cancel closes without saving. Save keeps your switches, your choice and your order.
- A hidden shelf keeps its books. It is only not shown on the main screen. The Wish list can be hidden too.
- A shelf of your own that you keep later stands near the top, until you move it.
- Read + listen, New on the shelf and Waiting longest can be hidden or moved here like the others.
- The switches, the choice and the order travel between your devices, so they are the same everywhere. If two devices changed them, the newer one wins whole.

### 20.33 Put a book away

- On the page of a book you own, “Put away” takes it off your shelf for good, without deleting it. It asks first.
- A book that is put away leaves every shelf, every count, What next? and Surprise me. The search still finds it, marked “Put away”, so you never buy it a second time.
- Settings › “Put away” (with the number, for example “Put away · 4”) lists these books. “Take out again” brings a book back. The book’s own page offers the same.

### 20.34 Join two books

- Sometimes one book stands twice, for example when two stores spell the title differently. Open one of them and tap “Same book as another…”. Choose the other book. The likeliest ones come first: the books of the same author. Then tap “Join”. The app asks once more.
- The other book’s copies, notes, tags and Up next place move to this book. Stars, note, cover, series and finishing day are taken over where this book has none. The further-along status wins: Finished beats Reading, and Reading beats Not read. The other book leaves the shelf.
- Joining cannot be taken apart again. From then on the stores’ lists keep both copies on the one book.
- Not yet tried on two real books.

### 20.35 Change several at once

- On a shelf’s page and on the page of the big filter, “Select” lets you pick books. Tap the covers to tick them. It works in the list and on the cover wall. “All” ticks every book on the page. “Done” ends the selecting.
- A bar at the bottom changes all ticked books in one go: Tag… (add a tag), Status (Not read, Reading or Finished), Up next, and Put away (asks first).

### 20.36 What changed

- Each time the Mac reads a store’s list, the app notes which books came and which left. Settings › What changed shows them, the newest read first, for example “Kobo · 18 November 2026”, with a plus before each book that came and a minus before each book that left.
- A read names at most 40 books; for more it says “and 12 more came”. The last 40 reads are kept.
- A small line at the very bottom of the main screen shows the latest read, for example “Kobo: 3 came, 1 left · 18 Nov”. A tap opens the page.
- A read that changed no book is not noted. A store’s very first read is not noted either, because it brings everything. Reads are noted from version 0.6 on. A Kindle list file you import by hand is not noted.

### 20.37 Correct a book

- At the bottom of a book’s page, “Correct title, author or series” opens a page with four fields: Title, Author, Series and Number in the series.
- Cancel closes without saving. Save keeps it, and needs a title. An empty Series takes the book out of its series.
- After you save, the store’s list no longer changes the title, the author or the series of this book. The button then says “(corrected by you)”.
- “Use the store’s words again” brings back, at once, the title, author and series the book had before your correction. From then on the store’s list may change them again.

### 20.38 What it is about

- When you open a book’s page, the app asks Apple Books and Open Library, once, what the book is about. If a catalogue has the publisher’s description, the page shows it under “What it is about”, with “From the publisher, as a catalogue lists it.”
- A long text is cut to five lines, with “More” and “Less” under it.
- Only the title and the author are sent. The answer is kept in your shelf file. When nothing is found, the app asks again after 30 days. When there is no connection, it asks again another time.
- Not yet tried on your real books.

### 20.39 Series length by hand

- On a series shelf's page tap “Set length” and type how many books the series has. Cancel closes without saving. Save keeps it.
- The heading then reads, for example, “3 of 7 · missing 2, 4, 6 and 7”.
- Your number stays even when a public catalogue says something else. An empty field takes your number away again.
- “Set length” is also on the series’ page (see The series’ page).

### 20.40 Where to buy

- A book on your Wish list has a block “Where to buy”.
- It shows Apple Books' price in Swedish kronor when Apple Books shows one. Otherwise it says Apple Books shows no price. When Apple lists several editions, the first one that is not free counts.
- Two links, “Look on Kobo” and “Look on Kindle”, open those stores' search pages in your browser. Kobo and Kindle do not let an app read their prices.

### 20.41 Lock-free books and sending

- A book is marked lock-free only when the app is sure. In this version that means your own files. A store book is never marked lock-free, even if its publisher sells it without a lock.
- On the Mac, a lock-free book has three buttons. Open in Apple Books opens the file in Books.
- Send to Kobo copies the file into the Dropbox folder Apps › Rakuten Kobo. A Kobo Libra Colour picks it up over Wi-Fi.
- Send to Kindle puts a copy in Downloads and opens Amazon's Send to Kindle page. There you choose that file.
- Some of your own EPUB books are kept by Apple Books as a folder, not as one file. Before 0.5 the app refused to send them (“opened-up folder”). Now Send to Kobo and Send to Kindle first pack such a book into one proper .epub file. Apple's own extra files (names starting with iTunes) are left out of the packed book. The original is only read, never changed.
- On iPhone and iPad the page says that sending is done on the Mac.
- Sending has not yet been proven from start to end.

### 20.42 Wish list

- Books you want but do not own. Add them with Add a book, from a search that found nothing, from a barcode scan, from a series page, or from Share on iPhone and iPad.
- When a wished book later turns up in a store's list, it moves from the Wish list to the shelf by itself.
- A part of a series that you do not own can be put on the wish list with one tap on the series’ page (see The series’ page).

### 20.43 At the library?

- On the page of a wish-list book, “At the library?” asks Sweden's national library catalogue (LIBRIS) whether libraries in Sweden have the title. It asks when you open the page.
- It shows in which forms: paper book, e-book or audiobook. It does not tell which library has it; “Open at the library” opens the catalogue's page for the title, and that page lists the libraries.
- Since 0.8 the same check is on a series’ page, for each missing or wished part that has a title.
- It tells that libraries in Sweden have it, not which one; the catalogue's page lists them. Only the title and the author are sent. When the catalogue cannot be reached, the app says so. It never remembers that as “not there”.
- Not yet tried on your real wish list.

### 20.44 Settings

- Open Settings with the cog button. It holds How it works, What's new, three choices under “Your shelf”, the lists and the version line.
- Under “Your shelf”: “Main screen and shelves” (see Main screen and shelves), “Put away” with its number (see Put a book away), “Kinds of notes” (see Reading notes) and “What changed” (see What changed).
- For each store the lists show how many books were found and when. Refresh reads them again. Import Kindle list takes in your Kindle library: Amazon's page saved as a PDF, or a CSV or JSON file.
- “Save the shelf as a list” has two buttons. “PDF” makes a printable list: title, author, series, stores, status and stars, with the wishes last. “Table” makes a file that a spreadsheet opens, with every column: title, author, series, number, stores, kind, language, status, finished, stars, note, bought and lock-free.
- Done closes Settings.

### 20.45 Your data and safety

- The shelf is one file in the app's iCloud Drive folder. Mac, iPhone and iPad share it.
- Your own choices (reading status, wishes) are merged book by book. The newer change wins.
- A safety copy is kept on each device once a day, 14 days back.
- Since version 0.3 the shelf file has a new format (2), because it also holds your stars, notes, gave-up books and what the catalogues said about series.
- A device that still has version 0.2 shows the shelf but changes nothing until you update it. This keeps the new things from being lost.
- Since version 0.5 the shelf file has a newer format (3), because it also holds the Up next list, your reading goals, each book's language and finishing day, and a series length you typed. A device that still has version 0.4 shows the shelf but changes nothing until you update it to 0.5.
- Since version 0.6 the shelf file has a newer format (4), because it also holds your tags, reading notes and their kinds, the filters you kept as shelves, the choice and order of your shelves, details you corrected by hand, what a book is about, and what changed with each read of a store’s list. A device that still has version 0.5 shows the shelf but changes nothing until you update it to 0.6.
- Since version 0.8 the shelf file has a newer format (5), because it also holds the mark on a book you put away, the stores’ collections on a copy, “done” on a note, and the parts of the main screen that you switched off. A device that still has version 0.7 shows the shelf but changes nothing until you update it to 0.8.
- Between devices: your reading notes and your kept shelves are merged one by one, and the newer change of each wins. A note or shelf you removed stays removed. The kinds of notes, and your choice and order of shelves, are kept as a whole: the newer one wins whole. The lists of what changed are put together.
- The Up next list and your goals are kept as a whole, each with the time of its last change. If two devices changed one, the newer one wins whole.
- The list for the device's own search stays on the device. Nothing is sent anywhere for it.
- What leaves your devices: for covers, series and prices, a book's title and author are sent to public book catalogues: Apple Books (iTunes Search), Open Library and Wikidata. For a barcode scan, the number is sent to Open Library and, if needed, Apple Books. Nothing else is sent, and never your whole list.
- Since 0.6, when you open a book’s page, its title and author are also sent to Apple Books and, if needed, Open Library, to ask what the book is about. Nothing else is sent. The answer is kept in your shelf file, so no device asks twice. When nothing is found, the app asks again after 30 days.
- Your reading notes, tags and kept shelves are never sent anywhere. Speaking a note and reading the words from a photo of a page happen on the device itself where the device can do so (see Reading notes).
- Since 0.7, when you open the page of a wish-list book, its title and author are sent to LIBRIS, Sweden's national library catalogue. Nothing else is sent. Nothing new is kept in the shelf file in 0.7: it keeps format 4. The quote of the day, the search in the notes and the cover wall use what is already there.
- Since 0.8, nothing new is sent anywhere. Your collections in Apple Books and Kobo are read on the Mac from the stores’ own files and stay in your shelf file. The library check on a series’ page sends only the title and the author, as on a wish.
- Cover pictures are also fetched from the stores' picture servers, as before.
- Kobo and Kindle prices are not asked for. Those two links open in your browser.
- The app asks a series catalogue once per series, and again after 60 days. A catalogue does not know every book. When it knows nothing, the app shows what it showed before.

