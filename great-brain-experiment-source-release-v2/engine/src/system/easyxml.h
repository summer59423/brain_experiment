#ifndef _EASYXML_H_
#define _EASYXML_H_
// A set of functions to simplify TinyXml

#ifndef __IPHONE__
#define USE_FILE_LOAD_BUFFER
#endif

#include "tinyxml/tinyxml.h"
#include <string>
#include <vector>

namespace EasyXML
{
	enum XMLDocType
	{
		DOC_ASSET = 0,		///< Load XML document from the game's assets
		DOC_USER,			///< Load XML document frrm the user's save data
 	};
    
    inline TiXmlDocument* createDocumentFromBuffer(void* buffer)
    {
        TiXmlDocument* doc = new TiXmlDocument();
        doc->Parse((const char *) buffer);
        return doc;
    }

	// Loads a document from the file system, returns the TiXMLDocument.
	inline TiXmlDocument* createDocument(const char* filename, XMLDocType docType = DOC_ASSET, bool* loaded = NULL)
	{
		TiXmlDocument* doc = NULL;
		char path[512];

#ifdef USE_FILE_LOAD_BUFFER

		FILE* file = NULL;


        // 1. 打印要加载的文件名，确认是否包含text-de.xml
        printf("EasyXML: 尝试加载文件: %s, 类型: %d\n", filename, docType);

		if (docType == DOC_ASSET)
		{
			file = Base::fileOpen(filename, false, Base::PATH_TYPE_DATA);

            // 2. 确认是否从assets加载
            printf("EasyXML: 尝试从assets加载: %s\n", filename);

		}
		else if (docType == DOC_USER)
		{	
			file = Base::fileOpenUserData(filename, false, false);
		}
		else
		{
			ASSERT_M(0, "Invalid docType passed to EasyXML::createDocument()");
		}

		if (file)
		{

			std::vector<char> fileData;
			int bytesRead = 0;

			do
			{
				static const int BUFFER_SIZE = 16384;

				unsigned char rawBuffer[BUFFER_SIZE];

				bytesRead = Base::read(file, BUFFER_SIZE, rawBuffer);

				fileData.insert(fileData.end(), rawBuffer, rawBuffer + bytesRead);
			}
			while (bytesRead > 0);

			doc = new TiXmlDocument(path);
			doc->Parse(&fileData[0]);

			Base::close(file);

			if (loaded)
			{
				*loaded = true;
			}
		}
		else
		{
			if (loaded)
			{
				*loaded = false;
			}
		}

		return doc;
#else
		
		if (docType == DOC_ASSET)
		{
			Base::getFilePath(filename, path);
			doc = new TiXmlDocument(path);

			if (loaded)
			{
				*loaded = true;
			}
		}
		else if (docType == DOC_USER)
		{
			doc = new TiXmlDocument();
			FILE* file = Base::fileOpenUserData(filename);
			if (file)
			{
				doc->LoadFile(file);
				Base::close(file);

				if (loaded)
				{
					*loaded = true;
				}
			}
			else
			{
				if (loaded)
				{
					*loaded = false;
				}
			}
		}
		else
		{
			ASSERT_M(0, "EasyXML::createDocument() failed with invalid document type for %s.", filename);
			if (loaded)
			{
				*loaded = false;
			}
		}
		
		
		return doc;
#endif
	}

	inline void saveFile(TiXmlDocument* doc, const char* fname)
	{
#ifdef __ANDROID__
		ASSERT_M(0, "EasyXML::saveFile() Not implemented for Android!");
		// FIXME
#else
		FILE* file = Base::fileOpenUserData(fname, true, true);
		doc->SaveFile(file);
		Base::close(file);
#endif
	}

	
	// Returns a node for the first child element with the specified name.  If required is set,
	// asserts if the element isn't found, otherwise returns NULL.
	inline TiXmlNode* firstChildElementNamed(TiXmlNode* node, const char* name, bool required = true)
	{
		TiXmlNode* childNode = node ? node->FirstChild(name) : NULL;
		
		if ((required == true) && (!childNode))
		{
			ASSERT_M(false, "Missing node in XML: %s\n", name);
		}
		
		return childNode;	
	}

	// Returns the text inside an element's tag
	inline const char* getText(TiXmlNode* node)
	{
		TiXmlElement* el = node ? node->ToElement() : NULL;

		if (el)
		{
			if (el->GetText() == NULL)
			{
				return "";
			}
			else
			{
				return el->GetText();
			}
		}
		else
		{
			return "";
		}
	}

	// Get an integer attribute from the node.  If required it set, asserts if the attribute isn't found
	// or is the wrong type, otherwise returns a default value.
	inline int getAttributeInt(TiXmlNode* node, const char* name, bool required = true, int defaultValue = 0)
	{
		TiXmlElement* el = node ? node->ToElement() : NULL;
		
		if ((required == true) && (!el))
		{
			ASSERT_M(false, "Node in XML of incorrect type: %s\n", name);		
		}
	
		int result;
		if (el && el->QueryIntAttribute(name, &result) == TIXML_SUCCESS)
		{	
			return result;
		}

		return defaultValue;
	}

	// Get an float attribute from the node.  If required it set, asserts if the attribute isn't found
	// or is the wrong type, otherwise returns a default value.
	inline float getAttributeFloat(TiXmlNode* node, const char* name, bool required = true, float defaultValue = 0.0f)
	{
		TiXmlElement* el = node ? node->ToElement() : NULL;
		
		if ((required == true) && (!el))
		{
			ASSERT_M(false, "Node in XML of incorrect type: %s\n", name);		
		}
	
		float result;
		if (el && el->QueryFloatAttribute(name, &result) == TIXML_SUCCESS)
		{	
			return result;
		}

		return defaultValue;
	}

	// Get a boolean attribute from the node.  If required it set, asserts if the attribute isn't found
	// or is the wrong type, otherwise returns a default value.
	inline bool getAttributeBool(TiXmlNode* node, const char* name, bool required = true, bool defaultValue = false)
	{
		TiXmlElement* el = node ? node->ToElement() : NULL;
		
		if ((required == true) && (!el))
		{
			ASSERT_M(false, "Node in XML of incorrect type: %s\n", name);
		}
	
		int result;
		if (el && el->QueryIntAttribute(name, &result) == TIXML_SUCCESS)
		{
			return (bool)result;
		}
		
		return defaultValue;
	}
	
	// Get an attribute from the node.  If required it set, asserts if the attribute isn't found
	// otherwise returns a default value.
	inline const char* getAttributeString(TiXmlNode* node, const char* name, bool required = true, const char* defaultValue = NULL)
	{
		TiXmlElement* el = node ? node->ToElement() : NULL;
		
		if ((required == true) && (!el))
		{
			ASSERT_M(false, "Node in XML of incorrect type: %s\n", name);
		}
	
		if (el)
		{
			const char* result = el->Attribute(name);
		
			if (result)
			{
				return result;
			}
			else if (required == true) // RAG: The sense of the required param seems to make this needed. Correct if I understood wrong
			{
				ASSERT_M(false, "Required attribute not found: %s\n", name);
			}
		}

		return defaultValue;
	}

	
	inline const char* getElementName(TiXmlNode* node)
	{
		TiXmlElement* el = node->ToElement();
		
		if (el)
		{
			return el->Value();
		}
		else
		{
			return "";
		}
	}

	inline TiXmlNode* createChildElement(TiXmlNode* parent, const char* name)
	{
		TiXmlElement* el = new TiXmlElement(name);
		parent->LinkEndChild(el);
		return el;
	}

	inline void setAttributeString(TiXmlNode* node, const char* name, const char* value)
	{
		TiXmlElement* el = node->ToElement();
		el->SetAttribute(name, value);
	}

	inline void setAttributeString(TiXmlNode* node, const char* name, const std::string value)
	{
		TiXmlElement* el = node->ToElement();
		el->SetAttribute(name, value.c_str());
	}

	inline void setAttributeFloat(TiXmlNode* node, const char* name, float value)
	{
		TiXmlElement* el = node->ToElement();
		el->SetDoubleAttribute(name, value);
	}

	inline void setAttributeInt(TiXmlNode* node, const char* name, int value)
	{
		TiXmlElement* el = node->ToElement();
		el->SetAttribute(name, value);
	}

	inline void setAttributeBool(TiXmlNode* node, const char* name, bool value)
	{
		TiXmlElement* el = node->ToElement();
		el->SetAttribute(name, value? "1": "0");
	}
}		

#endif
