unit UTFReader;

{ Code written by Schmackbolzen }

{$mode objfpc}{$H+}

interface

uses
  Classes,
  SysUtils,
  DynArrayTree;

type
  PUTFFile = ^TUTFFile;
  TUTFNode = TDynArrayTree.PTreeNode;
  TUTFFile = object
  private
    type RUTFNode = record
        NextNodeOffset,
        NameStringOffset,
        Flags,
        Zero,
        NextChildNodeOffset,
        MemSize,
        Size1,
        Size2,
        u1, u2, u3: Uint32;
      end;
    var
      FileStream: TFileStream;
      UTFInMemory: Pointer;
      NodeBlockPos, DataBlockPos, StringBlockPos, CurrentPos, MaxSize: Uint32;
      Depth, MaxDepth: Uint32;
      DataIsInNodes: Boolean;
      TreeLoaded: Boolean;

    procedure FreeRecursive(const Node: TDynArrayTree.PTreeNode);
    procedure ReadNode(const ReadAt: Uint32; const ParentNode: TDynArrayTree.PTreeNode; const IsChild: Boolean);
    function ReadInt: Uint32;
    function GetStringFromStringBlock(const offset: Uint32): String;
    procedure FreeUTFFileInMemory;
    procedure FreeUTFTree;
  public
    Tree: TDynArrayTree;
    function ReadUTFFile(const Path: String; const LoadDataIntoNodes: Boolean): Boolean;
    function GetAddress(const Offset: Uint32): Pointer;
    procedure Free;
  end;

implementation

uses
  Math;

procedure TUTFFile.FreeRecursive(const Node: TDynArrayTree.PTreeNode);
var
  CurrentNode: TDynArrayTree.PTreeNode;
begin
  CurrentNode := Node;
  while CurrentNode <> nil do
  begin
    if CurrentNode^.Content.Data <> nil then
      FreeAndNil(CurrentNode^.Content.Data);

    if CurrentNode^.ChildNode <> nil then
      FreeRecursive(CurrentNode^.ChildNode);

    CurrentNode := CurrentNode^.SiblingNode;
  end;
end;

function TUTFFile.GetAddress(const Offset: Uint32): Pointer;
begin
  Result := Pointer(UTFInMemory + Offset);
end;

function TUTFFile.GetStringFromStringBlock(const offset: Uint32): String;
var
  i, Count, strpos: Integer;
begin
  strpos := offset + StringBlockPos;
  i := strpos - 1;
  repeat
    Inc(i);
  until (Byte((UTFInMemory + i)^) = 0) or (i > MaxSize - strpos);
  Count := i - strpos;
  setlength(Result, Count);
  for i := 0 to Count - 1 do
    Result[i + 1] := Char((UTFInMemory + strpos + i)^);
end;

function TUTFFile.ReadInt: Uint32;
begin
  Result := Uint32((UTFInMemory + CurrentPos)^);
  CurrentPos += 4;
end;

procedure TUTFFile.ReadNode(const ReadAt: Uint32; const ParentNode: TDynArrayTree.PTreeNode; const IsChild: Boolean);
var
  NewNode: TDynArrayTree.PTreeNode;
  UTFNode: ^RUTFNode;
  NodeData: RNodeData;
begin
  MaxDepth := max(MaxDepth, Depth);
  CurrentPos := NodeBlockPos + ReadAt;
  repeat
    UTFNode := UTFInMemory + CurrentPos;
    NodeData.MemSize := UTFNode^.MemSize;
    NodeData.Size1 := UTFNode^.Size1;
    NodeData.Size2 := UTFNode^.Size2;
    NodeData.Data := nil;
    NodeData.Name := GetStringFromStringBlock(UTFNode^.NameStringOffset);
    if (UTFNode^.Flags and $FF) = $80 then
    begin
      NodeData.DataOffset := DataBlockPos + UTFNode^.NextChildNodeOffset;
      if DataIsInNodes then
      begin
        NodeData.Data := TMemoryStream.Create;
        NodeData.Data.WriteBuffer(GetAddress(NodeData.DataOffset)^, NodeData.Size1);
        NodeData.Data.Seek(0, soFromBeginning);
        NodeData.DataOffset := 0;
      end;
    end
    else
      NodeData.DataOffset := 0;

    NewNode := tree.AddNode(ParentNode, NodeData, IsChild);
    if (UTFNode^.NextChildNodeOffset > 0) and (UTFNode^.flags = $10) then
      ReadNode(UTFNode^.NextChildNodeOffset, NewNode, True);

    CurrentPos := NodeBlockPos + UTFNode^.NextNodeOffset;
  until UTFNode^.NextNodeOffset = 0;
end;

function TUTFFile.ReadUTFFile(const Path: String; const LoadDataIntoNodes: Boolean): Boolean;
var
  bufInt: Uint32;
  NodeData: RNodeData;
begin
  Result := False;
  DataIsInNodes := LoadDataIntoNodes;
  try
    FileStream := TFileStream.Create(path, fmOpenRead);
    MaxSize := FileStream.Size;
    UTFInMemory := GetMem(FileStream.Size);
    FileStream.ReadBuffer(UTFInMemory^, FileStream.Size);
    CurrentPos := 0;
    MaxDepth := 0;
    Depth := 0;
    bufInt := ReadInt;
    TreeLoaded := False;
    if bufInt = $20465455 then
    begin
      bufInt := ReadInt;
      if (bufInt = $101) then
      begin
        Result := True;
        NodeBlockPos := ReadInt;
        CurrentPos += 12;
        StringBlockPos := ReadInt;
        CurrentPos += 8;
        DataBlockPos := ReadInt;
        NodeData.Data := nil;
        NodeData.Name := 'StartNode';
        Tree.Init(NodeData);
        ReadNode(0, Tree.GetNode(0), True);
        tree.SetToMinimumSize;
        TreeLoaded := True;
      end;
    end;
  finally
    FileStream.Free;
    if DataIsInNodes then
      FreeUTFFileInMemory;
  end;
end;

procedure TUTFFile.FreeUTFFileInMemory;
begin
  if UTFInMemory <> nil then
  begin
    Freemem(UTFInMemory);
    UTFInMemory := nil;
  end;
end;

procedure TUTFFile.FreeUTFTree;
begin
  if TreeLoaded then
  begin
    FreeRecursive(Tree.GetNode(0));
    Tree.Free;
    TreeLoaded := False;
  end;
end;

procedure TUTFFile.Free;
begin
  FreeUTFTree;
  FreeUTFFileInMemory;
end;

end.
