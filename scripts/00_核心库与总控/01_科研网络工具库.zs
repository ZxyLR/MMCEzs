#priority 10000
#loader crafttweaker reloadable

import crafttweaker.item.IItemStack;
import crafttweaker.oredict.IOreDictEntry;
import crafttweaker.util.Math;
import crafttweaker.world.IFacing;
import crafttweaker.world.IBlockPos;
import crafttweaker.item.IIngredient;
import mods.modularmachinery.BlockArrayBuilder;
import mods.modularmachinery.BlockArray;
import mods.modularmachinery.RecipePrimer;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.FactoryRecipeThread;
import native.net.minecraftforge.fml.common.FMLCommonHandler;
import mods.modularmachinery.RecipeModifier;
import mods.modularmachinery.RecipeModifierBuilder;
import novaeng.MMAltar;
import novaeng.Function;
import novaeng.StringUtils;
import native.java.lang.Object;
import mods.zenutils.StringList;

zenClass Utils{
    zenConstructor(){}

    function od(item as IItemStack) as IOreDictEntry {

        return item.ores[0];
    }

    function Hex(number as long) as string {
        if (number == 0) {
            return "0";
        }

        val hexChars = "0123456789ABCDEF";
        var result = "";
        var number1 = number;
        
        while (number1 != 0) {
            val remainder = number1 % 16;
            result = hexChars[remainder] + result;
            number1 = number1 / 16;
        }

        return result;
    }

    static modid as string[] = [
        "minecraft",
        "novaeng_core",
        "thermalfoundation",
        "mekanism",
        "mets",
        "enderio",
        "taiga",
        "tconstruct",
        "astraladditions"
    ];

    function getOdItemFromPriority(od as IOreDictEntry) as IItemStack{

        if (isNull(od.firstItem))return <minecraft:stone>;

        var clq as IItemStack = null;
        var i = 0;
        while (i < modid.length) {
            for item in od.items{
                if (item.definition.owner == modid[i]){
                    clq = item;
                    break;
                }
            }
            if (!isNull(clq))break;
            i += 1;
        }

        return isNull(clq) ? od.firstItem : clq;
    }

    function compareItem(IIngredient1 as IIngredient,IIngredient2 as IIngredient) as bool {

        return (IIngredient1.amount(1).commandString.replaceAll(">.*","") == IIngredient2.amount(1).commandString.replaceAll(">.*",""));
    }

    function listHasItem(IIngredient1 as IIngredient[],IIngredient2 as IIngredient) as bool{

        var i = 0;
        if (IIngredient1.length == 0){
            return false;
        }
        for item in IIngredient1 {
            if(compareItem(item,IIngredient2)){
                break;
            } else {
                i += 1; 
            }
        }
        if (i == IIngredient1.length){
            return false;
        } else {
            return true;
        }
    }

    function mergeItemList(items as IIngredient[]) as IIngredient[] {

        var zzcl as IIngredient[] = [];
        for item in items{
            if (listHasItem(zzcl,item)) {
                var lssz as IIngredient[] = [];
                for item1 in zzcl{
                    if (compareItem(item,item1)){
                        lssz += item1 * (item1.amount + item.amount);
                    } else {
                        lssz += item1;
                    }
                }
                zzcl = lssz;
            } else {
                zzcl += item;
            }
        }
        return zzcl;
    }

    function buildModifierReplacementBlockArray(block as IItemStack, posSet as IBlockPos[]) as BlockArray {
        val blockArray as BlockArrayBuilder = BlockArrayBuilder.newBuilder();
        for pos in posSet{
            blockArray.addBlock(pos.x,pos.y,pos.z,block.asBlock().definition.defaultState);
        }
        return (blockArray.getBlockArray());
    }

    function isClient() as bool {
        return FMLCommonHandler.instance().getEffectiveSide().isClient();
    }

    function isServer() as bool {
        return !isClient();
    }

    function addBloodAltarRecipe(output as IItemStack, input as IItemStack,tier as int,maxNeed as int,need as int,drainRate as int) as void{
        mods.bloodmagic.BloodAltar.addRecipe(output,input,tier,maxNeed,need,drainRate);
        MMAltar.registerRecipe(need,maxNeed,tier,input,output);
    }

    function setMachineCoreThread(machine as string, CoreThreads as string[]) as void {
        for value in CoreThreads {
            MachineModifier.addCoreThread(machine,FactoryRecipeThread.createCoreThread(value));
        }
    }

    function manaModifier(speed as double,out as bool,mode as int,affectChance as bool) as RecipeModifier{
        return RecipeModifierBuilder.create("gugu-utils:mana_pertick",out ? "output" : "input",speed,mode,affectChance).build();
    }

    function energyModifier(speed as double,out as bool,mode as int,affectChance as bool) as RecipeModifier{
        return RecipeModifierBuilder.create("modularmachinery:energy",out ? "output" : "input",speed,mode,affectChance).build();
    }

    function fluidModifier(speed as double,out as bool,mode as int,affectChance as bool) as RecipeModifier{
        return RecipeModifierBuilder.create("modularmachinery:fluid",out ? "output" : "input",speed,mode,affectChance).build();
    }

    function itemModifier(speed as double,out as bool,mode as int,affectChance as bool) as RecipeModifier{
        return RecipeModifierBuilder.create("modularmachinery:item",out ? "output" : "input",speed,mode,affectChance).build();
    }

    function timeModifier(speed as double,out as bool,mode as int) as RecipeModifier{
        return RecipeModifierBuilder.create("modularmachinery:duration",out ? "output" : "input",speed,mode,false).build();
    }

    function manaModifier(speed as double,out as bool,mode as int) as RecipeModifier{
        return manaModifier(speed,out,mode,false);
    }

    function energyModifier(speed as double,out as bool,mode as int) as RecipeModifier{
        return energyModifier(speed,out,mode,false);
    }

    function fluidModifier(speed as double,out as bool,mode as int) as RecipeModifier{
        return fluidModifier(speed,out,mode,false);
    }

    function itemModifier(speed as double,out as bool,mode as int) as RecipeModifier{
        return itemModifier(speed,out,mode,false);
    }

    function timeModifier(speed as double,out as bool) as RecipeModifier{
        return timeModifier(speed,out,1);
    }

    function manaModifier(speed as double,out as bool) as RecipeModifier{
        return manaModifier(speed,out,1,false);
    }

    function energyModifier(speed as double,out as bool) as RecipeModifier{
        return energyModifier(speed,out,1,false);
    }

    function fluidModifier(speed as double,out as bool) as RecipeModifier{
        return fluidModifier(speed,out,1,false);
    }

    function itemModifier(speed as double,out as bool) as RecipeModifier{
        return itemModifier(speed,out,1,false);
    }

    function getText(key as string) as string{
        return Function.getText(key);
    }

    function getText(key as string,obj as Object[]) as string{
        return Function.getText(key,obj);
    }

    function getTexts(key as string) as string[]{
        return StringUtils.getTexts(key);
    }

    function getTexts(key as string,obj as Object[]) as string[]{
        return StringUtils.getTexts(key,obj);
    }

    static diffs as string[int] = {
        1:"§a§l§n1§a",
        2:"§a§l§n2§a",
        3:"§a§l§n3§a",
        4:"§b§l§n4§b",
        5:"§b§l§n5§b",
        6:"§5§l§n6§5",
        7:"§5§l§n7§5",
        8:"§5§l§n8§5",
        9:"§6§l§n9§6",
        10:"§6§l§n10§6",
        11:"§c§l§n11§c",
        12:"§c§l§n12§c",
        13:"§4§l§n13§c",
        14:"§4§l§n14§c",
        14:"§4§l§n15§c",
    };

    function getDifficulty(pre as int,post as int) as string{
        return getText("new.difficulty.tooltip") + diffs[pre] + "." + post;
    }

    function getDifficulty(pre as int,post as string) as string{
        return getText("new.difficulty.tooltip") + diffs[pre] + post;
    }

    function getDifficulty(text as string) as string{
        return getText("new.difficulty.tooltip") + text;
    }

    function createrStringList() as StringList{
        return StringList.empty();
    }

    function createStringList(arg as string) as StringList{
        return StringList.singletonList(arg);
    }

    function createStringList(list as string[]) as StringList{
        return StringList.create(list);
    }
}

global utils as Utils = Utils();
global IntMax as int = 2147483647;
global LongMax as long = 9223372036854775807 as long;
global IntMin as int = -2147483648;
global LongMin as long = -9223372036854775808 as long;