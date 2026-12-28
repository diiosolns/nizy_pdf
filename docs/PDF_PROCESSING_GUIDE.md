# PDF processing guide

How the tools turn files into new ones. Everything runs on the phone.

## Steps of a job

1. **Open.** PDFium opens each source and asks for the password if there is one.
2. **Check.** The free space must cover the expected result and 20 MB more.
3. **Prepare.** PDFium writes a repaired copy without encryption to `library/working`. The app's own code reads only these copies, so it never meets a damaged or locked file.
4. **Build.** The new file is written in a separate isolate, with progress. Stop is checked between objects and pictures.
5. **Verify.** PDFium reopens the new file. The page count must match, and the first page must draw.
6. **Keep.** The file moves to `library/copies` and appears under Files you made. Any failure before this point deletes everything the job wrote.

Originals are opened for reading only.

## Code

| File in `lib/data/pdf/tools` | Does |
|---|---|
| `pdf_objects.dart`, `pdf_filters.dart` | Objects of the PDF format: reading, writing and unpacking |
| `pdf_source_file.dart`, `pdf_writer.dart` | Reading a prepared copy, and writing a new file |
| `pdf_assembly.dart` | Merge, split, extract, rotate and remove |
| `pdf_compression.dart`, `jpeg.dart` | Compress |
| `images_to_pdf.dart` | Images to PDF |
| `tool_worker.dart` | The isolate, progress and Stop |

`lib/data/tools/tool_runner.dart` carries out the steps above.

## Pages

A new file gets the chosen pages and only what they use. Fonts and pictures shared by pages are stored once.

- **Kept:** text, pictures, page size, rotation, annotations, form fields, layers, and links and outline entries whose target page is in the file.
- **Forms:** in a merge, fields with the same name are renamed, so that each copy keeps its own answers.
- **Not kept, except by Compress:** accessibility tags, page labels, attachments of the document. Digital signatures stop being valid in every new file, because any change breaks them.

## Compression

| Level | Pictures | Use |
|---|---|---|
| Keep quality | Not changed | Tidying a file |
| Balanced | At most 150 dots per inch, JPEG quality 75 | Reading and normal printing |
| Smallest | At most 96 dots per inch, JPEG quality 55 | Sending |

A picture is replaced only when the new version is smaller. Text and drawings are never turned into pictures. If the whole file is not smaller, nothing is saved and the app says so.

Pictures in CMYK, with a colour table, in JPEG 2000 or in fax formats are left as they are.

## Images to PDF

Each picture gets a page of its own: A4, Letter, or the size of the picture. Automatic orientation follows the picture. A JPEG is stored without loss and turned by the page. Other types are decoded by the phone and stored as JPEG, or without loss when that is smaller. Place, time and camera data are left out.

## Limits

- One job at a time, while the app is open. Android or iOS may stop it in the background, and then nothing is saved.
- A split makes at most 50 files.
- A file from another app that arrives during a job opens at once and ends the job.
