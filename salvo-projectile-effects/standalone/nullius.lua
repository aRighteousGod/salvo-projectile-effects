-- Nullius uses two military magazines and its own industrial materials. Keep
-- SALVO's batch sizes. These anchors include the first usable native assembler.
return {
    compound={"nullius-demolitions-1", {"nullius-battery-1",2}, {"cliff-explosives",1}},
    corrosive={"nullius-demolitions-1", {"nullius-sodium-sulfate",5}, {"nullius-acid-sulfuric",20}},
    oxyfluoride={"nullius-hydrocarbon-combustion-3", {"cliff-explosives",3}, {"nullius-diesel",10}},
    arc={"nullius-electronics-2", {"nullius-battery-1",4}, {"nullius-processor-1",1}, extra="nullius-demolitions-1"},
    morphium={"nullius-electronics-3", {"nullius-processor-2",1}, {"nullius-plastic",2}},
    cryo={"nullius-demolitions-1", {"nullius-battery-1",2}, {"nullius-water",20}},
    hexafluoride={"nullius-uranium-processing", {"nullius-uranium",1}, {"nullius-acid-sulfuric",20}},
    neutron={"nullius-wildlife-management-1", {"nullius-enriched-uranium",1}, {"nullius-processor-2",1}}
}
