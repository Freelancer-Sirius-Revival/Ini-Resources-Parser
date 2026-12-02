unit DynArrayTree;
                         
{ Code written by Schmackbolzen }

{$mode ObjFPC}{$H+}

interface

uses
  Classes,
  SysUtils,
  genericdynarray2;

type
  RNodeData = record
    MemSize, Size1, Size2, DataOffset, StringBlockIndex: cardinal;
    Name: string;
    Data: TMemoryStream;
  end;

type
  TDynArrayTree = object
  public
    type
    PTreeNode = ^RTreeNode;

    RTreeNode = record
      Content: RNodeData;
      Id: cardinal;
      SiblingNode, ChildNode, Parent, LastSibling: PTreeNode
    end;

  private
    type
    TFreeItems = object
      VirtualSize: cardinal;
      Slots: specialize TGenericDynArray<cardinal>;
      procedure Init; inline;
      procedure AddSlot(const Index: cardinal); inline;
      procedure RemoveSlot(const Index: cardinal); inline;
      function GetFreeSlot: cardinal; inline;
    end;
  var
    FreeItems: TFreeItems;
    Tree: specialize TGenericDynArray<RTreeNode>;
    {$IfDef Debug}
    FInitialized: UInt32;
    FInitAddress: Pointer;
    {$EndIf}

  public
    procedure Init(const Content: RNodeData); inline;
    function AddNode(const Parent: PTreeNode; const Content: RNodeData; const IsChildNode: boolean): PTreeNode; inline;
    procedure RemoveNode(const Node: PTreeNode); inline;
    function GetNode(const Index: cardinal): PTreeNode; inline;
    procedure SetToMinimumSize;
    procedure Free;
  end;

  TDynArrayTreeEnumerator = object
  private
    FCurrent: TDynArrayTree.PTreeNode;
  public
    constructor Create;
    destructor Destroy;
    function StepNext: boolean; enumerator MoveNext;
    property Value: TDynArrayTree.PTreeNode read FCurrent; enumerator Current;
  end;

implementation

constructor TDynArrayTreeEnumerator.Create;
begin
  FCurrent := nil;
end;

destructor TDynArrayTreeEnumerator.Destroy;
begin
  inherited;
end;

function TDynArrayTreeEnumerator.StepNext: boolean;
begin
  if FCurrent = nil then
    exit(False);
  FCurrent := FCurrent^.SiblingNode;
  Result := True;
end;

procedure TDynArrayTree.TFreeItems.Init; inline;
begin
  Slots.init;
  VirtualSize := 0;
end;

procedure TDynArrayTree.TFreeItems.AddSlot(const Index: cardinal); inline;
begin
  Inc(VirtualSize);
  if VirtualSize <= slots.length then
  begin
    Slots.GetAtIndex(VirtualSize - 1)^ := Index;
  end
  else
  begin
    Slots.Append;
    Slots.GetLastEntry^ := Index;
  end;
end;

procedure TDynArrayTree.TFreeItems.RemoveSlot(const Index: cardinal); inline;
begin
  Dec(VirtualSize);
  slots.GetAtIndex(Index)^ := slots.GetAtIndex(VirtualSize)^;
end;

function TDynArrayTree.TFreeItems.GetFreeSlot: cardinal; inline;
begin
  if VirtualSize > 0 then
  begin
    Result := slots.GetAtIndex(0)^;
    RemoveSlot(0);
  end
  else
  begin
    Result := 0;
  end;
end;

procedure TDynArrayTree.Init(const Content: RNodeData); inline;
var
  Node: ^RTreeNode;
begin
  {$IfDef Debug}
  FInitialized := InitVal;
  FInitAddress := @self;
  {$EndIf}
  FreeItems.init;
  Tree.init;
  Node := Tree.Append;
  Node^.Content := Content;
  Node^.SiblingNode := nil;
  Node^.ChildNode := nil;
  Node^.Id := 0;
  Node^.Parent := nil;
end;

function TDynArrayTree.AddNode(const Parent: PTreeNode; const Content: RNodeData; const IsChildNode: boolean): PTreeNode; inline;
var
  FreeIndex, TreeIndex: cardinal;
  Node, ParentNode, SiblingNode, CurrentNode: PTreeNode;
begin
  {$IfDef Debug}
  Assert(FInitialized=InitVal,'Not initialized!');
  Assert(FInitAddress=@self,'Copy used!');
  {$EndIf}
  FreeIndex := FreeItems.GetFreeSlot;
  if FreeIndex = 0 then
  begin
    TreeIndex := Tree.AppendI;
    Node := Tree.GetLastEntry;
  end
  else
  begin
    Node := Tree.GetAtIndex(FreeIndex);
    TreeIndex := FreeIndex;
  end;
  Node^.Content := Content;
  Node^.SiblingNode := nil;
  Node^.ChildNode := nil;
  Node^.Parent := Parent;
  Node^.Id := TreeIndex;
  Node^.LastSibling := nil;
  if IsChildNode then
  begin
    ParentNode := Parent;
    if ParentNode^.ChildNode <> nil then   //Child already present, add as sibling
    begin
      CurrentNode := ParentNode^.ChildNode;
      if CurrentNode^.LastSibling <> nil then
      begin
        SiblingNode := CurrentNode^.LastSibling;
      end
      else
        SiblingNode := CurrentNode;
      SiblingNode^.SiblingNode := Node;
      CurrentNode^.LastSibling := Node;
    end
    else
      Parent^.ChildNode := Node;

  end
  else
    Parent^.SiblingNode := Node;
  Result := Node;
end;

procedure TDynArrayTree.RemoveNode(const Node: PTreeNode); inline;
var
  NodeToDelete, ParentNode: PTreeNode;
  Next: cardinal;
begin
  {$IfDef Debug}
  Assert(FInitialized=InitVal,'Not initialized!');
  Assert(FInitAddress=@self,'Copy used!');
  {$EndIf}
  FreeItems.AddSlot(Node^.Id);
  NodeToDelete := Node;
  if NodeToDelete^.Parent <> nil then
  begin
    ParentNode := NodeToDelete^.Parent;
    if ParentNode^.ChildNode = Node then
      ParentNode^.ChildNode := nil
    else if ParentNode^.SiblingNode = Node then
    begin
      ParentNode^.SiblingNode := NodeToDelete^.SiblingNode;
      if NodeToDelete^.SiblingNode <> nil then
        NodeToDelete^.SiblingNode^.Parent := ParentNode;
    end;
  end;
  if (NodeToDelete^.LastSibling <> nil) and (NodeToDelete^.SiblingNode <> nil) then
  begin
    NodeToDelete^.SiblingNode^.LastSibling := NodeToDelete^.LastSibling;
  end;
  while True do
  begin
    Next := NodeToDelete^.ChildNode^.Id;
    if Next > 0 then
    begin
      FreeItems.AddSlot(Next);
      NodeToDelete := Tree.GetAtIndex(Next);
    end
    else
      break;
  end;
end;

function TDynArrayTree.GetNode(const Index: cardinal): PTreeNode; inline;
begin
  {$IfDef Debug}
  Assert(FInitialized=InitVal,'Not initialized!');
  Assert(FInitAddress=@self,'Copy used!');
  {$EndIf}
  Result := Tree.GetAtIndex(Index)
end;

procedure TDynArrayTree.SetToMinimumSize;
begin
  {$IfDef Debug}
  Assert(FInitialized=InitVal,'Not initialized!');
  Assert(FInitAddress=@self,'Copy used!');
  {$EndIf}
  tree.FreeUnused;
end;

procedure TDynArrayTree.Free;
begin
  {$IfDef Debug}
  Assert(FInitialized=InitVal,'Not initialized!');
  Assert(FInitAddress=@self,'Copy used!');
  {$EndIf}
  tree.Resize(0);
  tree.FreeUnused;
end;

end.
