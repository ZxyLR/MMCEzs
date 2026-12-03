#priority 1000
#loader contenttweaker

import mods.contenttweaker.VanillaFactory;
import mods.contenttweaker.Block;
import mods.contenttweaker.BlockMaterial;
import mods.contenttweaker.SoundType;
import mods.contenttweaker.CreativeTab;
import mods.contenttweaker.IBlockAction;
import mods.contenttweaker.IBlockColorSupplier;
import mods.contenttweaker.IBlockFaceSupplier;
import crafttweaker.block.IBlock;
import crafttweaker.block.IBlockDefinition;
import crafttweaker.block.IBlockProperties;
import crafttweaker.block.IBlockPattern;
import crafttweaker.block.IBlockState;
import crafttweaker.block.IBlockStateMatcher;
import crafttweaker.block.IMaterial;
import crafttweaker.block.IMobilityFlag;
import mods.contenttweaker.AxisAlignedBB;
import mods.contenttweaker.DropHandler;
import mods.contenttweaker.IItemColorSupplier;
import mods.contenttweaker.PushReaction;
import mods.contenttweaker.ResourceLocation;

val xiemian as Block  = VanillaFactory.createDirectionalBlock("xiemian", <blockmaterial:rock>, "HORIZONTAL");
xiemian.lightOpacity = 0;
xiemian.blockHardness = 1.0;
xiemian.blockResistance = 5.0;
xiemian.toolClass = "pickaxe";
xiemian.toolLevel = 3;
xiemian.blockSoundType = <soundtype:snow>;
xiemian.slipperiness = 0.75;
xiemian.lightValue = 0;
xiemian.blockLayer = "TRANSLUCENT";
xiemian.fullBlock = false;
xiemian.register();

function createblock(id as string, bmi as BlockMaterial, light as int, blockHa as float, blockR as float, cla as string, toolL as int, sound as SoundType, slipperi as float, light2 as float){
var Block = mods.contenttweaker.VanillaFactory.createBlock(id, bmi);
Block.lightOpacity = light;
Block.blockHardness = blockHa;
Block.blockResistance = blockR;
Block.toolClass = cla;
Block.toolLevel = toolL;
Block.blockSoundType = sound;
Block.slipperiness = slipperi;
Block.lightValue = light2;
Block.register();
}
createblock("circuit_board", <blockmaterial:rock>, 3, 1.0, 5.0, "pickaxe", 3, <soundtype:snow>, 0.75,0);
createblock("coil", <blockmaterial:rock>, 3, 1.0, 5.0, "pickaxe", 3, <soundtype:snow>, 0.75,0);
createblock("energy_core", <blockmaterial:rock>, 3, 1.0, 5.0, "pickaxe", 3, <soundtype:snow>, 0.75,0);
createblock("compute_module", <blockmaterial:rock>, 3, 1.0, 5.0, "pickaxe", 3, <soundtype:snow>, 0.75,0);
createblock("wire", <blockmaterial:rock>, 3, 1.0, 5.0, "pickaxe", 3, <soundtype:snow>, 0.75,0);
createblock("jxxm_block", <blockmaterial:rock>, 3, 1.0, 5.0, "pickaxe", 3, <soundtype:snow>, 0.75,1);
createblock("casing1", <blockmaterial:rock>, 3, 1.0, 5.0, "pickaxe", 3, <soundtype:snow>, 0.75, 0);
createblock("casing2", <blockmaterial:rock>, 3, 1.5, 6.0, "pickaxe", 3, <soundtype:snow>, 0.75, 0);
createblock("casing3", <blockmaterial:rock>, 3, 2.0, 7.0, "pickaxe", 3, <soundtype:snow>, 0.75, 0);
createblock("casing4", <blockmaterial:rock>, 3, 2.5, 8.0, "pickaxe", 3, <soundtype:snow>, 0.75, 0);
createblock("casing5", <blockmaterial:rock>, 3, 3.0, 9.0, "pickaxe", 3, <soundtype:snow>, 0.75, 0);
createblock("casing6", <blockmaterial:rock>, 3, 3.5, 10.0, "pickaxe", 3, <soundtype:snow>, 0.75, 0);
createblock("casing7", <blockmaterial:rock>, 3, 4.0, 11.0, "pickaxe", 3, <soundtype:snow>, 0.75, 0);
createblock("casing8", <blockmaterial:rock>, 3, 4.5, 12.0, "pickaxe", 3, <soundtype:snow>, 0.75, 0);
createblock("lbk", <blockmaterial:rock>, 3, 4.5, 12.0, "pickaxe", 10, <soundtype:snow>, 0.6, 15);
createblock("csm_block", <blockmaterial:rock>, 3, 4.5, 12.0, "pickaxe", 10, <soundtype:snow>, 0.6, 15);
createblock("goujian1", <blockmaterial:rock>, 3, 4.5, 12.0, "pickaxe", 10, <soundtype:snow>, 0.6, 5);
createblock("goujian2", <blockmaterial:rock>, 3, 4.5, 12.0, "pickaxe", 10, <soundtype:snow>, 0.6, 10);
createblock("goujian3", <blockmaterial:rock>, 3, 4.5, 12.0, "pickaxe", 10, <soundtype:snow>, 0.6, 15);


// ===== Pixcall 2026-10-29 新增 15 个色彩面板（X 形边框）=====
createblock("color_panel_1", <blockmaterial:rock>, 3, 1.5, 6.0, "pickaxe", 3, <soundtype:snow>, 0.75, 0);
createblock("color_panel_2", <blockmaterial:rock>, 3, 1.5, 6.0, "pickaxe", 3, <soundtype:snow>, 0.75, 0);
createblock("color_panel_3", <blockmaterial:rock>, 3, 1.5, 6.0, "pickaxe", 3, <soundtype:snow>, 0.75, 0);
createblock("color_panel_4", <blockmaterial:rock>, 3, 1.5, 6.0, "pickaxe", 3, <soundtype:snow>, 0.75, 0);
createblock("color_panel_5", <blockmaterial:rock>, 3, 1.5, 6.0, "pickaxe", 3, <soundtype:snow>, 0.75, 0);
createblock("color_panel_6", <blockmaterial:rock>, 3, 1.5, 6.0, "pickaxe", 3, <soundtype:snow>, 0.75, 0);
createblock("color_panel_7", <blockmaterial:rock>, 3, 1.5, 6.0, "pickaxe", 3, <soundtype:snow>, 0.75, 0);
createblock("color_panel_8", <blockmaterial:rock>, 3, 1.5, 6.0, "pickaxe", 3, <soundtype:snow>, 0.75, 0);
createblock("color_panel_9", <blockmaterial:rock>, 3, 1.5, 6.0, "pickaxe", 3, <soundtype:snow>, 0.75, 0);
createblock("color_panel_10", <blockmaterial:rock>, 3, 1.5, 6.0, "pickaxe", 3, <soundtype:snow>, 0.75, 0);
createblock("color_panel_11", <blockmaterial:rock>, 3, 1.5, 6.0, "pickaxe", 3, <soundtype:snow>, 0.75, 0);
createblock("color_panel_12", <blockmaterial:rock>, 3, 1.5, 6.0, "pickaxe", 3, <soundtype:snow>, 0.75, 0);
createblock("color_panel_13", <blockmaterial:rock>, 3, 1.5, 6.0, "pickaxe", 3, <soundtype:snow>, 0.75, 0);
createblock("color_panel_14", <blockmaterial:rock>, 3, 1.5, 6.0, "pickaxe", 3, <soundtype:snow>, 0.75, 0);
createblock("color_panel_15", <blockmaterial:rock>, 3, 1.5, 6.0, "pickaxe", 3, <soundtype:snow>, 0.75, 0);
