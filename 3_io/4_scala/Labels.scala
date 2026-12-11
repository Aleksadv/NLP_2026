import scala.io.Source
import java.nio.file.{Files, Paths}
object Labels extends App {
  require(args.length == 1, "usage: Labels products.tsv")
  val src = Source.fromFile(args(0), "UTF-8")
  val labels = try src.getLines().zipWithIndex.flatMap { case (s,i) =>
    val f = s.split("\\t",-1)
    require(f.length == 3 && f(0).nonEmpty && f(1).nonEmpty, "line "+(i+1))
    val cell = f(0)+" "+f(1)
    val copies = f(2).toInt
    require(cell.length <= 20 && copies >= 0 && copies <= 1000, "line "+(i+1))
    Vector.fill(copies)(cell.padTo(20,' ').mkString)
  }.toVector finally src.close()
  val pages = labels.grouped(24).zipWithIndex.map { case (cells,i) =>
    val rows = cells.padTo(24," "*20).grouped(3).map(_.mkString(" | "))
    "Page "+(i+1)+"\n"+rows.mkString("\n")
  }.toVector
  Files.write(Paths.get("labels.txt"), pages.mkString("\n\f\n").getBytes("UTF-8"))
  println("labels="+labels.size+" pages="+pages.size)
}
