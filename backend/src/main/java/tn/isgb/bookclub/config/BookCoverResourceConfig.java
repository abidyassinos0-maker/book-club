package tn.isgb.bookclub.config;

import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.ResourceHandlerRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

import tn.isgb.bookclub.service.CouvertureLivreStorageService;

/** Makes saved cover files available to the public catalogue. */
@Configuration
public class BookCoverResourceConfig implements WebMvcConfigurer {

    private final CouvertureLivreStorageService storage;

    public BookCoverResourceConfig(CouvertureLivreStorageService storage) {
        this.storage = storage;
    }

    @Override
    public void addResourceHandlers(ResourceHandlerRegistry registry) {
        String location = storage.getDirectory().toUri().toString();
        if (!location.endsWith("/")) location += "/";
        registry.addResourceHandler("/uploads/book-covers/**")
                .addResourceLocations(location);
    }
}
