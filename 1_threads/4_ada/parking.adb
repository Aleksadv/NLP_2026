with Ada.Text_IO; use Ada.Text_IO;
procedure Parking is
   protected Lot is
      entry Enter;
      procedure Leave;
      procedure Stats (Peak, Done, Left : out Natural);
   private
      Used, Highest, Visits : Natural := 0;
   end Lot;
   protected body Lot is
      entry Enter when Used < 3 is
      begin
         Used := Used + 1;
         Highest := Natural'Max (Highest, Used);
      end Enter;
      procedure Leave is
      begin
         Used := Used - 1; Visits := Visits + 1;
      end Leave;
      procedure Stats (Peak, Done, Left : out Natural) is
      begin
         Peak := Highest; Done := Visits; Left := Used;
      end Stats;
   end Lot;
   task type Car;
   task body Car is
   begin
      for I in 1 .. 2 loop
         Lot.Enter; delay 0.02; Lot.Leave;
      end loop;
   end Car;
   P, D, L : Natural;
begin
   declare
      Fleet : array (1 .. 6) of Car;
   begin null; end;
   Lot.Stats (P,D,L);
   Put_Line ("visits=" & D'Image & " peak=" & P'Image & " left=" & L'Image);
end Parking;
