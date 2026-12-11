import Foundation
struct Item: Decodable {
    let name: String
    let quantity: Int
}
func escape(_ s: String) -> String {
    s.replacingOccurrences(of: "&", with: "&amp;")
     .replacingOccurrences(of: "<", with: "&lt;")
     .replacingOccurrences(of: ">", with: "&gt;")
}
do {
    guard CommandLine.arguments.count == 2 else { throw Issue.usage }
    let input = URL(fileURLWithPath: CommandLine.arguments[1])
    let items = try JSONDecoder().decode([Item].self, from: Data(contentsOf: input))
    guard items.allSatisfy({ $0.quantity >= 0 }) else { throw Issue.quantity }
    let rows = items.map { "<tr><td>\(escape($0.name))</td><td>\($0.quantity)</td></tr>" }
    let html = """
    <!doctype html><html lang="ru"><meta charset="utf-8"><title>Каталог</title>
    <h1>Каталог</h1><table><tr><th>Название</th><th>Количество</th></tr>
    \(rows.joined(separator: "\n"))
    </table></html>
    """
    try html.write(toFile:"catalog.html", atomically:true, encoding:.utf8)
    print("items=\(items.count)")
} catch {
    FileHandle.standardError.write(Data("Error: \(error)\n".utf8))
    exit(1)
}
enum Issue: Error { case usage, quantity }
