open System
open System.IO
open System.Xml
open System.Collections.Generic
let lines = File.ReadAllLines(fsi.CommandLineArgs.[1])
if lines.Length = 0 || lines.[0] <> "id\tname\tcategory" then failwith "expected TSV header"
let ids = HashSet<int>()
let items = lines |> Array.skip 1 |> Array.mapi (fun i s ->
    match s.Split('\t') with
    | [|raw; name; category|] ->
        match Int32.TryParse(raw) with
        | true,id when id>0 && ids.Add(id) && name<>"" && category<>"" ->
            id, XmlConvert.VerifyXmlChars(name), XmlConvert.VerifyXmlChars(category)
        | _ -> failwithf "invalid values: line %d" (i+2)
    | _ -> failwithf "expected three columns: line %d" (i+2))
let save () =
    let settings = XmlWriterSettings(Indent=true)
    use w = XmlWriter.Create("catalog.xml",settings)
    w.WriteStartElement("catalog")
    for id,name,category in items do
        w.WriteStartElement("item")
        w.WriteAttributeString("id",string id)
        w.WriteElementString("name",name)
        w.WriteElementString("category",category)
        w.WriteEndElement()
    w.WriteEndElement()
save()
printfn "items=%d" items.Length
