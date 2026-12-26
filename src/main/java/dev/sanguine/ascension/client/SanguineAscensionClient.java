package dev.sanguine.ascension.client;

import com.mojang.logging.LogUtils;
import net.neoforged.api.distmarker.Dist;
import net.neoforged.fml.common.Mod;

@Mod(value = "sanguine_ascension", dist = Dist.CLIENT)
public final class SanguineAscensionClient {
    public SanguineAscensionClient() {
        LogUtils.getLogger().info("Sanguine Ascension client entry");
    }
}
