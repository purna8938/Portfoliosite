/*
 *  Copyright 2024 Purna sai kiran Ponnam
 *
 *  Licensed under the Apache License, Version 2.0 (the "License");
 *  you may not use this file except in compliance with the License.
 *  You may obtain a copy of the License at
 *
 *      http://www.apache.org/licenses/LICENSE-2.0
 *
 *  Unless required by applicable law or agreed to in writing, software
 *  distributed under the License is distributed on an "AS IS" BASIS,
 *  WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 *  See the License for the specific language governing permissions and
 *  limitations under the License.
 */
package com.ponsportfolio.ponsportfolio.core.models;

import org.apache.sling.api.resource.Resource;
import org.apache.sling.models.annotations.DefaultInjectionStrategy;
import org.apache.sling.models.annotations.Model;
import org.apache.sling.models.annotations.injectorspecific.ValueMapValue;

import java.util.List;

@Model(adaptables = Resource.class, defaultInjectionStrategy = DefaultInjectionStrategy.OPTIONAL)
public class BlogModel {

    @ValueMapValue
    private String heading;

    @ValueMapValue
    private String subheading;

    @ValueMapValue
    private List<BlogItem> posts;

    @ValueMapValue
    private String viewAllLink;

    public String getHeading() {
        return heading;
    }

    public String getSubheading() {
        return subheading;
    }

    public List<BlogItem> getPosts() {
        return posts;
    }

    public String getViewAllLink() {
        return viewAllLink;
    }

    public static class BlogItem {
        @ValueMapValue
        private String title;

        @ValueMapValue
        private String excerpt;

        @ValueMapValue
        private String image;

        @ValueMapValue
        private String date;

        @ValueMapValue
        private String category;

        @ValueMapValue
        private String readTime;

        @ValueMapValue
        private String url;

        public String getTitle() {
            return title;
        }

        public String getExcerpt() {
            return excerpt;
        }

        public String getImage() {
            return image;
        }

        public String getDate() {
            return date;
        }

        public String getCategory() {
            return category;
        }

        public String getReadTime() {
            return readTime;
        }

        public String getUrl() {
            return url;
        }
    }
}