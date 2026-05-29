/*
 * Flyweight Pattern (structural)
 * Theme: UI widgets and shapes
 * Share immutable icon style data across many widget instances.
 */
#include <iostream>
#include <map>
#include <memory>
#include <string>
struct IconStyle{ std::string glyph, color; };
struct IconFactory{
    std::map<std::string,std::shared_ptr<IconStyle>> cache;
    std::shared_ptr<IconStyle> get(const std::string& glyph, const std::string& color){
        std::string key = glyph + ":" + color; auto it = cache.find(key); if (it != cache.end()) return it->second;
        auto style = std::make_shared<IconStyle>(IconStyle{glyph, color}); cache[key] = style; return style;
    }
};
int main(){ std::cout<<"=== Flyweight Demo ===\n"; IconFactory f; for(int i=0;i<5;++i){ auto s=f.get("bell","blue"); std::cout<<"Notification "<<i<<" uses "<<s->glyph<<"/"<<s->color<<"\n"; } std::cout<<"Cached styles: "<<f.cache.size()<<"\n=== Done ===\n"; }
