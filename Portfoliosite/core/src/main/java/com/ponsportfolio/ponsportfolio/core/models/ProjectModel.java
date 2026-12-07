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
public class ProjectModel {

    @ValueMapValue
    private String heading;

    @ValueMapValue
    private String subheading;

    @ValueMapValue
    private List<ProjectItem> projects;

    public String getHeading() {
        return heading;
    }

    public String getSubheading() {
        return subheading;
    }

    public List<ProjectItem> getProjects() {
        return projects;
    }

    public static class ProjectItem {
        @ValueMapValue
        private String title;

        @ValueMapValue
        private String description;

        @ValueMapValue
        private String image;

        @ValueMapValue
        private String liveUrl;

        @ValueMapValue
        private String githubUrl;

        @ValueMapValue
        private List<String> technologies;

        @ValueMapValue
        private boolean featured;

        public String getTitle() {
            return title;
        }

        public String getDescription() {
            return description;
        }

        public String getImage() {
            return image;
        }

        public String getLiveUrl() {
            return liveUrl;
        }

        public String getGithubUrl() {
            return githubUrl;
        }

        public List<String> getTechnologies() {
            return technologies;
        }

        public boolean isFeatured() {
            return featured;
        }
    }
}