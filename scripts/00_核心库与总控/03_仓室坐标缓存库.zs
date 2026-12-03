#priority 19000
#loader crafttweaker reloadable

import crafttweaker.block.IBlock;
import crafttweaker.block.IBlockState;
import crafttweaker.data.IData;
import crafttweaker.item.IItemStack;
import crafttweaker.world.IBlockPos;
import mods.modularmachinery.IBlockStatePredicate;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.MachineStructureFormedEvent;
import native.hellfirepvp.modularmachinery.common.tiles.base.TileMultiblockMachineController;
import native.net.minecraft.nbt.NBTTagCompound;
import native.net.minecraft.nbt.NBTTagList;
import native.net.minecraft.util.math.BlockPos;

// ============================================================================
// 《科技之境 - VerX》多方块仓室坐标缓存公共库（开发包 A 新增底座）
// 放置路径：.minecraft/scripts/00_核心库与总控/03_仓室坐标缓存库.zs
// 职责：
//   1. 在多方块结构成型时通过 getBlockPosInPattern() 遍历已匹配的结构 自动缓存所有输入/输出仓室坐标至 customData，
//      天然兼容控制器 4 个朝向旋转，彻底告别硬编码相对偏移与每 tick 全结构扫描。
//   2. 完整适配 VerX 现有 modularmachinery:*、mmce_complement:* 与 mmceguiext:* 物品/流体/能源仓室。
//   3. 缓存缺失时自动懒重建，并提供带耐久附魔判定的仓内物品耐久扣除工具。
//
// 快速用法示例：
//   MMEvents.onStructureFormed("my_machine", function(event as MachineStructureFormedEvent) {
//       verxBusCache.cacheFromFormedEvent(event);
//   });
//   val itemIns = verxBusCache.getItemInputPositions(ctrl);
//   for pos in itemIns {
//       val handler = ctrl.world.getItemHandler(pos);
//       if (!isNull(handler)) { ... }
//   }
// ============================================================================

zenClass VerxBusCacheLib {
    zenConstructor() {}

    function makePos(x as int, y as int, z as int) as IBlockPos {
        return BlockPos(x, y, z).wrapper;
    }

    // ------------------------------------------------------------------------
    // VerX 仓室方块判定（覆盖 modularmachinery、mmce_complement 与 mmceguiext）
    // ------------------------------------------------------------------------
    function isItemInputBlock(block as IBlock) as bool {
        if (isNull(block) || isNull(block.definition)) {
            return false;
        }
        val id = block.definition.id;
        return id == "modularmachinery:blockinputbus"
            || id == "modularmachinery:blockmeiteminputbus"
            || id == "mmce_complement:me_item_inventory_input_bus"
            || id == "mmce_complement:me_input_assembly"
            || id == "mmce_complement:me_inventory_input_assembly"
            || id == "mmce_complement:input_assembly_hatch"
            || id == "mmce_complement:me_ore_dict_input_bus"
            || id == "modularmachinery:blockmepatternprovider"
            || id == "mmce_complement:me_pattern_provider_ii"
            || id == "mmce_complement:me_data_pattern_provider_ii"
            || id == "mmce_complement:data_input_assembly_hatch";
    }

    function isItemOutputBlock(block as IBlock) as bool {
        if (isNull(block) || isNull(block.definition)) {
            return false;
        }
        val id = block.definition.id;
        return id == "modularmachinery:blockoutputbus"
            || id == "modularmachinery:blockmeitemoutputbus"
            || id == "mmce_complement:output_assembly_hatch";
    }

    function isFluidInputBlock(block as IBlock) as bool {
        if (isNull(block) || isNull(block.definition)) {
            return false;
        }
        val id = block.definition.id;
        return id == "modularmachinery:blockfluidinputhatch"
            || id == "modularmachinery:blockmefluidinputbus"
            || id == "mmce_complement:me_fluid_inventory_input_bus";
    }

    function isFluidOutputBlock(block as IBlock) as bool {
        if (isNull(block) || isNull(block.definition)) {
            return false;
        }
        val id = block.definition.id;
        return id == "modularmachinery:blockfluidoutputhatch"
            || id == "modularmachinery:blockmefluidoutputbus";
    }

    function isEnergyInputBlock(block as IBlock) as bool {
        if (isNull(block) || isNull(block.definition)) {
            return false;
        }
        val id = block.definition.id;
        return id == "modularmachinery:blockenergyinputhatch"
            || id == "mmce_complement:flux_input_hatch"
            || id == "mmceguiext:e_in";
    }

    function isEnergyOutputBlock(block as IBlock) as bool {
        if (isNull(block) || isNull(block.definition)) {
            return false;
        }
        val id = block.definition.id;
        return id == "modularmachinery:blockenergyoutputhatch"
            || id == "mmce_complement:flux_output_hatch"
            || id == "mmceguiext:e_out";
    }

    function normalizeKey(key as string) as string {
        if (isNull(key)) {
            return "";
        }
        val lower = key.toLowerCase();
        if (lower == "item_in" || lower == "input" || lower == "inputbus" || lower == "inputhandler") {
            return "verx_bus_item_in";
        }
        if (lower == "item_out" || lower == "output" || lower == "outputbus" || lower == "outputhandler") {
            return "verx_bus_item_out";
        }
        if (lower == "fluid_in" || lower == "fluidinput" || lower == "fluidin") {
            return "verx_bus_fluid_in";
        }
        if (lower == "fluid_out" || lower == "fluidoutput" || lower == "fluidout") {
            return "verx_bus_fluid_out";
        }
        if (lower == "energy_in" || lower == "energyinput" || lower == "energyin") {
            return "verx_bus_energy_in";
        }
        if (lower == "energy_out" || lower == "energyoutput" || lower == "energyout") {
            return "verx_bus_energy_out";
        }
        return "";
    }

    // ------------------------------------------------------------------------
    // 核心：扫描已成型结构并写入控制器 customData 缓存
    // ------------------------------------------------------------------------
    function getControllerTile(ctrl as IMachineController) as TileMultiblockMachineController {
        if (isNull(ctrl)) {
            return null;
        }
        if (ctrl instanceof TileMultiblockMachineController) {
            return ctrl as TileMultiblockMachineController;
        }
        if (isNull(ctrl.world)) {
            return null;
        }
        val rawTile = ctrl.world.native.getTileEntity(ctrl.pos.native);
        if (!isNull(rawTile) && (rawTile instanceof TileMultiblockMachineController)) {
            return rawTile as TileMultiblockMachineController;
        }
        return null;
    }

    // MMCE 返回已按成型方向旋转的相对坐标，调用方只需加上控制器坐标。
    function getMatchedBlockPositions(ctrl as IMachineController) as IBlockPos[] {
        val matchBlock as IBlockStatePredicate = function(state as IBlockState) as bool {
            return true;
        };
        return ctrl.getBlockPosInPattern(matchBlock);
    }

    function cacheBusCoordinates(ctrl as IMachineController) as void {
        if (isNull(ctrl) || isNull(ctrl.world) || ctrl.world.remote) {
            return;
        }
        val controllerTile = this.getControllerTile(ctrl);
        if (isNull(controllerTile) || !controllerTile.isStructureFormed()) {
            return;
        }

        val itemIns = NBTTagList();
        val itemOuts = NBTTagList();
        val fluidIns = NBTTagList();
        val fluidOuts = NBTTagList();
        val energyIns = NBTTagList();
        val energyOuts = NBTTagList();

        val origin = ctrl.pos;
        for relPos in this.getMatchedBlockPositions(ctrl) {
            val worldPos = this.makePos(origin.x + relPos.x, origin.y + relPos.y, origin.z + relPos.z);
            val blk = ctrl.world.getBlock(worldPos);
            var busList as NBTTagList = null;
            if (this.isItemInputBlock(blk)) {
                busList = itemIns;
            } else if (this.isItemOutputBlock(blk)) {
                busList = itemOuts;
            } else if (this.isFluidInputBlock(blk)) {
                busList = fluidIns;
            } else if (this.isFluidOutputBlock(blk)) {
                busList = fluidOuts;
            } else if (this.isEnergyInputBlock(blk)) {
                busList = energyIns;
            } else if (this.isEnergyOutputBlock(blk)) {
                busList = energyOuts;
            }
            if (isNull(busList)) {
                continue;
            }
            val entry = NBTTagCompound();
            entry.setInteger("x", worldPos.x);
            entry.setInteger("y", worldPos.y);
            entry.setInteger("z", worldPos.z);
            busList.appendTag(entry);
        }

        // 直接使用 MMCE 暴露的原生 NBT；此版本未向 ZenScript 暴露 copy()。
        val data as NBTTagCompound = controllerTile.getCustomDataTag();
        data.setInteger("verx_bus_cached", 2);
        data.setTag("verx_bus_item_in", itemIns);
        data.setTag("verx_bus_item_out", itemOuts);
        data.setTag("verx_bus_fluid_in", fluidIns);
        data.setTag("verx_bus_fluid_out", fluidOuts);
        data.setTag("verx_bus_energy_in", energyIns);
        data.setTag("verx_bus_energy_out", energyOuts);
        controllerTile.setCustomDataTag(data);
        controllerTile.markNoUpdateSync();
    }

    function cacheFromFormedEvent(event as MachineStructureFormedEvent) as void {
        if (isNull(event)) {
            return;
        }
        this.cacheBusCoordinates(event.controller);
    }

    function readCachedPositions(ctrl as IMachineController, storageKey as string) as IBlockPos[] {
        var result = [] as IBlockPos[];
        if (isNull(ctrl) || storageKey == "") {
            return result;
        }
        val raw = ctrl.customData.asMap()[storageKey];
        if (isNull(raw)) {
            return result;
        }
        val list = raw.asList();
        if (isNull(list)) {
            return result;
        }
        for item in list {
            if (isNull(item)) {
                continue;
            }
            val posMap = item.asMap();
            if (isNull(posMap) || isNull(posMap["x"]) || isNull(posMap["y"]) || isNull(posMap["z"])) {
                continue;
            }
            result += this.makePos(posMap["x"].asInt(), posMap["y"].asInt(), posMap["z"].asInt());
        }
        return result;
    }

    // 通用读取接口：如尚未建立缓存，则自动按需构建一次
    function getBusCoordinates(ctrl as IMachineController, key as string) as IBlockPos[] {
        val storageKey = this.normalizeKey(key);
        if (isNull(ctrl) || storageKey == "") {
            return [] as IBlockPos[];
        }
        val map = ctrl.customData.asMap();
        val cacheVersion = map["verx_bus_cached"];
        if (isNull(cacheVersion) || cacheVersion.asInt() != 2 || isNull(map[storageKey])) {
            this.cacheBusCoordinates(ctrl);
        }
        return this.readCachedPositions(ctrl, storageKey);
    }

    // 快捷读取方法
    function getItemInputPositions(ctrl as IMachineController) as IBlockPos[] {
        return this.getBusCoordinates(ctrl, "item_in");
    }

    function getItemOutputPositions(ctrl as IMachineController) as IBlockPos[] {
        return this.getBusCoordinates(ctrl, "item_out");
    }

    function getFluidInputPositions(ctrl as IMachineController) as IBlockPos[] {
        return this.getBusCoordinates(ctrl, "fluid_in");
    }

    function getFluidOutputPositions(ctrl as IMachineController) as IBlockPos[] {
        return this.getBusCoordinates(ctrl, "fluid_out");
    }

    function getEnergyInputPositions(ctrl as IMachineController) as IBlockPos[] {
        return this.getBusCoordinates(ctrl, "energy_in");
    }

    function getEnergyOutputPositions(ctrl as IMachineController) as IBlockPos[] {
        return this.getBusCoordinates(ctrl, "energy_out");
    }

    // ------------------------------------------------------------------------
    // 扩展工具：查找结构内指定方块坐标（适用于自定义核心方块/催化剂槽位定位）
    // ------------------------------------------------------------------------
    function matchesBlockItem(target as IItemStack, blk as IBlock) as bool {
        if (isNull(target) || isNull(blk) || isNull(blk.definition)) {
            return false;
        }
        val targetBlock = target.asBlock();
        if (isNull(targetBlock) || isNull(targetBlock.definition)) {
            return false;
        }
        if (blk.definition.id != targetBlock.definition.id) {
            return false;
        }
        return target.metadata == 32767 || blk.meta == target.metadata;
    }

    function findMatchingBlocks(ctrl as IMachineController, targets as IItemStack[]) as IBlockPos[] {
        var found = [] as IBlockPos[];
        if (isNull(ctrl) || isNull(ctrl.world) || isNull(targets) || targets.length == 0) {
            return found;
        }
        val origin = ctrl.pos;
        for relPos in this.getMatchedBlockPositions(ctrl) {
            val worldPos = this.makePos(origin.x + relPos.x, origin.y + relPos.y, origin.z + relPos.z);
            val blk = ctrl.world.getBlock(worldPos);
            for target in targets {
                if (this.matchesBlockItem(target, blk)) {
                    found += worldPos;
                    break;
                }
            }
        }
        return found;
    }

    // ------------------------------------------------------------------------
    // 扩展工具：安全扣除输入仓内指定工具/转子的耐久（遵循原版耐久附魔减免）
    // ------------------------------------------------------------------------
    function getUnbreakingLevel(stack as IItemStack) as int {
        if (isNull(stack) || !stack.hasTag) {
            return 0;
        }
        val tag = stack.tag;
        if (isNull(tag) || isNull(tag.asMap()["ench"])) {
            return 0;
        }
        val enchList = tag.asMap()["ench"].asList();
        if (isNull(enchList)) {
            return 0;
        }
        for ench in enchList {
            val eMap = ench.asMap();
            if (!isNull(eMap) && !isNull(eMap["id"]) && eMap["id"].asInt() == 34 && !isNull(eMap["lvl"])) {
                return eMap["lvl"].asInt();
            }
        }
        return 0;
    }

    function consumeItemDurability(ctrl as IMachineController, target as IItemStack, durabilityCost as int) as bool {
        if (isNull(ctrl) || isNull(target) || durabilityCost <= 0 || isNull(ctrl.world) || ctrl.world.remote) {
            return false;
        }
        val inputPositions = this.getItemInputPositions(ctrl);
        for pos in inputPositions {
            val handler = ctrl.world.getItemHandler(pos);
            if (isNull(handler)) {
                continue;
            }
            var slot = 0;
            val slotCount = handler.size;
            while (slot < slotCount) {
                val stack = handler.getStackInSlot(slot);
                if (!isNull(stack) && !stack.isEmpty && stack.definition.id == target.definition.id) {
                    if (stack.maxDamage <= 0) {
                        if (target.metadata == 32767 || stack.metadata == target.metadata) {
                            return true;
                        }
                    } else {
                        val unbreaking = this.getUnbreakingLevel(stack);
                        var actualDamage = 0;
                        var i = 0;
                        while (i < durabilityCost) {
                            if (unbreaking <= 0 || ctrl.world.random.nextInt(unbreaking + 1) == 0) {
                                actualDamage += 1;
                            }
                            i += 1;
                        }
                        if (actualDamage <= 0) {
                            return true;
                        }
                        val nextDamage = stack.damage + actualDamage;
                        val updated = nextDamage >= stack.maxDamage ? handler.setStackInSlot(slot, null) : handler.setStackInSlot(slot, stack.withDamage(nextDamage));
                        if (updated) {
                            return true;
                        }
                    }
                }
                slot += 1;
            }
        }
        return false;
    }
}

global verxBusCache as VerxBusCacheLib = VerxBusCacheLib();
