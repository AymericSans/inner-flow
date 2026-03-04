import Foundation

/// Lightweight RFC 4180 CSV parser — no external dependencies.
/// Handles quoted fields (embedded commas, newlines, escaped quotes) and
/// provides a helper to split pipe-delimited step strings.
enum CSVParser {

    // MARK: - CSV → [[String]]

    /// Parse a CSV string into rows of field strings.
    /// - Quoted fields may contain commas, newlines, and escaped `""` pairs.
    /// - Trailing empty rows are dropped.
    static func parse(_ csv: String) -> [[String]] {
        var rows: [[String]] = []
        var currentRow: [String] = []
        var currentField = ""
        var inQuotes = false
        var i = csv.startIndex

        while i < csv.endIndex {
            let c = csv[i]

            if inQuotes {
                if c == "\"" {
                    let next = csv.index(after: i)
                    if next < csv.endIndex && csv[next] == "\"" {
                        // Escaped double-quote inside a quoted field
                        currentField.append("\"")
                        i = csv.index(after: next)
                        continue
                    } else {
                        inQuotes = false
                    }
                } else {
                    currentField.append(c)
                }
            } else {
                switch c {
                case "\"":
                    inQuotes = true
                case ",":
                    currentRow.append(currentField)
                    currentField = ""
                case "\r":
                    break // skip CR in CRLF line endings
                case "\n":
                    currentRow.append(currentField)
                    currentField = ""
                    if !currentRow.allSatisfy({ $0.isEmpty }) {
                        rows.append(currentRow)
                    }
                    currentRow = []
                default:
                    currentField.append(c)
                }
            }

            i = csv.index(after: i)
        }

        // Flush the last field / row
        currentRow.append(currentField)
        if !currentRow.allSatisfy({ $0.isEmpty }) {
            rows.append(currentRow)
        }

        return rows
    }

    // MARK: - Pipe-separated steps

    /// Split a pipe-delimited steps string into individual step strings,
    /// trimming surrounding whitespace and dropping empty segments.
    static func parseSteps(_ raw: String) -> [String] {
        raw.split(separator: "|", omittingEmptySubsequences: true)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }
}
