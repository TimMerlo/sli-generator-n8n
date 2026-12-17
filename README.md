# SLI Generator: n8n automation for air cargo export documents

A self-hosted n8n workflow that turns an order spreadsheet into a finished Shipper's Letter of Instruction (SLI) in Word format. It runs on macOS and Windows, needs no cloud account and no paid API, and all data in this repository is fake.

![Sample SLI](docs/sample_SLI_preview.png)

## Demo video (1:25)

https://github.com/user-attachments/assets/d62fa31c-464e-49b1-a1a1-54180b1e28de

An order spreadsheet goes in, and a ready Shipper's Letter of Instruction (.docx) comes out.
Automation developed by Teymur Adigozalov. Fake data, AI voice.

## The problem

In an airline's cargo and parts shipping team, every outbound shipment needs an SLI. For each shipment, an employee had to:

- read the order spreadsheet (shipper, consignee, part numbers, quantities),
- look up the air waybill (AWB) number and destination in a stock spreadsheet,
- find the correct HS code and goods description for every part number,
- and type everything into a Word template, keeping it on one page.

The work was repetitive and slow, and a single typo in an HS code or AWB number can delay a shipment at customs. Shipments with many similar items, such as aircraft tires, made the form long and error-prone.

## The solution

A small web form. The employee uploads the order file, selects their name and whether the shipment contains dangerous goods (DG), and presses Submit. A completed SLI downloads within seconds, and a copy is saved to a folder.

## How it works

1. **Form trigger.** Order file (.xls or .xlsx), employee, DG yes/no.
2. **Parse order** (Code node). Finds the shipper, consignee, order number and the item table, even though the sheet layout has merged cells and labels in different columns.
3. **Stock lookup.** Reads the AWB number and destination from the stock spreadsheet. If the order is missing, the form asks for an updated stock file instead of failing silently.
4. **HS code table** (n8n Data table). Known part numbers are filled in automatically. For new ones, a second form page asks for the description and HS code once, and saves the answer for next time. The table grows with use, and a human always confirms new codes.
5. **Fill SLI** (Code node with JSZip). Edits the XML inside the Word template: one goods row per part, quantity in its own column, DG marker, employee ID, and a compact layout that fits one page.
6. **Download and save.** The SLI downloads in the browser, and a copy goes to the `output/` folder.

### Business rules built in

- **Box rule.** One merged quantity cell in the order means one group of rows. The SLI lists as many items as there are boxes.
- **Tire exception.** All tire rows collapse into a single line with the total count, for example `PNEUMATIC RUBBER AIRCRAFT TIRES (36 PCS) - 4011.30.0010`. The employee is asked for the description and HS code only once, however many tire part numbers are in the order.

## Tech

- n8n 2.x, self-hosted (Form trigger, Code nodes, Data tables, conditional branches)
- JavaScript, JSZip, direct editing of Word (.docx) XML
- One workflow file for macOS and Windows 10/11. Start scripts set the folder paths, so nothing is hard-coded.

## Challenges I solved

- **Locked-down Windows PC.** The production machine has no admin rights and a proxy that inspects HTTPS traffic. I wrote an installer that works without admin rights and trusts the Windows certificate store.
- **Word layout.** The template must stay on one page for 1 to 5 goods lines. I removed empty paragraphs, resized rows to the amount of text, and split a grey header cell to place the DG marker, because tab stops rendered differently in different Word processors.
- **Messy input.** Order sheets have merged cells and changing column positions. The parser finds fields by their labels instead of fixed cell addresses.
- **Character encoding.** Azerbaijani letters were corrupted when I moved the workflow between computers through the clipboard. I solved it by exporting the workflow with ASCII escape sequences.
- **Real-world exceptions.** The tire rule came directly from the daily work: the form should ask once and the SLI should show a total, not 36 separate lines.

## Try it with demo data

All names, addresses, part numbers and AWB numbers here are invented.

- `sample/DEMO_ACME_001.xlsx` is a demo order. It contains two ordinary parts and six tires with two tire part numbers.
- `sample/SLI_DEMO_ACME_001.docx` is the result.
- Demo employees: `J.DOE` and `A.SMITH`.

Setup:

- macOS: double-click `start_n8n.command`, create the n8n account, run the workflow "Setup: load HS codes" once, then open `http://localhost:5678/form/sli`.
- Windows: follow `windows/WINDOWS_SETUP.txt`.
- More detail: `USER_GUIDE.txt`.

## Results

- Time per SLI: from about **5 minutes** by hand to **10 seconds – 1 minute** with the generator.
- Volume: about **1,000 SLIs a year** (roughly 20 a week).
- Time saved: about **65–80 hours a year**, close to two working weeks.
- No cloud cost, no per-run fees, and the HS code table makes repeat shipments almost fully automatic.

## What I would add next

- Validation of HS codes against the official US tariff database, with a warning for unconfirmed codes.
- A weekly report of shipments and new part numbers.
- Automatic email of the SLI to the consignee's forwarder after approval.

---

Developed by **Teymur Adigozalov** · [GitHub profile](https://github.com/TimMerlo)
